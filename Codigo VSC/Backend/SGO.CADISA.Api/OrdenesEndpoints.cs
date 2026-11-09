using System.Globalization;
using System.Security.Claims;
using Microsoft.EntityFrameworkCore;
using SGO.CADISA.Api.Authorization;
using SGO.CADISA.Application.InterfazServicios;
using Microsoft.AspNetCore.Antiforgery;
using Microsoft.AspNetCore.Mvc;
using SGO.CADISA.Application.Objetos;
using SGO.CADISA.Infrastructure.Persistence;
using SGO.CADISA.Application.InterfazAD;
using SGO.CADISA.Application.LogicaNegocio.Ordenes;

namespace SGO.CADISA.Api;

public static class OrdenesEndpoints
{
    private const int TamanoPaginaMaximo = 100;

    public static void MapOrdenesEndpoints(this WebApplication app)
    {
        var lectura = app.MapGroup("/api/ordenes")
            .RequireAuthorization(CadisaPolicies.OrderRead);

        var gestion = app.MapGroup("/api/ordenes")
            .RequireAuthorization(CadisaPolicies.OrderManagement);

        // Listado de órdenes.
        lectura.MapGet(
            "/",
            async Task<IResult> (
                [AsParameters] ObtenerOrdenServicioRequest request,
                ClaimsPrincipal principal,
                MostrarOrdenServicioLogica logica,
                CancellationToken cancellationToken) =>
            {
                if (!PaginaValida(request))
                {
                    return Results.BadRequest(new
                    {
                        mensaje = "La paginación no es válida."
                    });
                }

                var tecnico = await ResolverTecnicoAsync(
                    principal, logica, cancellationToken);

                if (tecnico.Prohibido)
                    return Results.Forbid();

                var resultado = await logica.ListAsync(
                    request,
                    tecnico.EmpleadoId,
                    cancellationToken);

                return Results.Ok(resultado);
            });

        // SPRINT 3 - TAREA 1
        // Agenda exclusiva del técnico autenticado.
        lectura.MapGet(
            "/mi-agenda",
            async Task<IResult> (
                [AsParameters] ObtenerOrdenServicioRequest request,
                ClaimsPrincipal principal,
                MostrarOrdenServicioLogica logica,
                CancellationToken cancellationToken) =>
            {
                if (!PaginaValida(request))
                {
                    return Results.BadRequest(new
                    {
                        mensaje = "La paginación no es válida."
                    });
                }

                var tecnico = await ResolverTecnicoAsync(
                    principal, logica, cancellationToken);

                if (tecnico.Prohibido ||
                    !tecnico.EmpleadoId.HasValue)
                {
                    return Results.Forbid();
                }

                var resultado = await logica.ObtenerMiAgendaAsync(
                    tecnico.EmpleadoId.Value,
                    request.Pagina,
                    request.TamanoPagina,
                    cancellationToken);

                return Results.Ok(resultado);
            })
            .RequireAuthorization(CadisaPolicies.TechnicianOnly);

        // Detalle de una orden.
        lectura.MapGet(
            "/{ordenCompletaId:int}/detalle",
            async Task<IResult> (
                int ordenCompletaId,
                ClaimsPrincipal principal,
                MostrarOrdenServicioLogica logica,
                CancellationToken cancellationToken) =>
            {
                var tecnico = await ResolverTecnicoAsync(
                    principal, logica, cancellationToken);

                if (tecnico.Prohibido)
                    return Results.Forbid();

                var detalle = await logica.ObtenerDetalleAsync(
                    ordenCompletaId,
                    tecnico.EmpleadoId,
                    cancellationToken);

                return detalle is null
                    ? Results.NotFound(new
                    {
                        mensaje = "No se encontró la orden de servicio."
                    })
                    : Results.Ok(detalle);
            });

        // ============================================
        // SPRINT 3 - TAREA 2
        // CAMBIAR ESTADO DE UNA ORDEN DEL TÉCNICO
        // ============================================

        lectura.MapPatch(
            "/{ordenCompletaId:int}/estado-tecnico",
            async Task<IResult> (
                int ordenCompletaId,
                CambiarEstadoOrdenTecnicoRequest request,
                ClaimsPrincipal principal,
                CambiarEstadoOrdenTecnicoLogica logica,
                HttpContext httpContext,
                IAntiforgery antiforgery,
                CancellationToken cancellationToken) =>
            {
                // 1. Validar token de seguridad.
                if (!await antiforgery.IsRequestValidAsync(
                    httpContext))
                {
                    return Results.BadRequest(new
                    {
                        mensaje = "El token de seguridad no es válido."
                    });
                }

                // 2. Obtener el usuario autenticado.
                if (!int.TryParse(
                    principal.FindFirstValue(
                        ClaimTypes.NameIdentifier),
                    NumberStyles.None,
                    CultureInfo.InvariantCulture,
                    out var usuarioId))
                {
                    return Results.Forbid();
                }

                // 3. Solicitar el cambio de estado.
                // La lógica y el acceso a datos comprueban:
                // - Que la orden pertenezca al técnico.
                // - Que la transición esté permitida.
                // - Que exista el estado solicitado.
                // - Que Reprogramada incluya motivo.
                var resultado = await logica.CambiarAsync(
                    ordenCompletaId,
                    usuarioId,
                    request,
                    cancellationToken);

                // 4. Responder según el resultado.
                return resultado.Resultado switch
                {
                    ResultadoCambioEstadoOrdenTecnico.Actualizada =>
                        Results.Ok(resultado),

                    ResultadoCambioEstadoOrdenTecnico.OrdenNoEncontrada =>
                        Results.NotFound(resultado),

                    ResultadoCambioEstadoOrdenTecnico.TransicionInvalida =>
                        Results.Conflict(resultado),

                    ResultadoCambioEstadoOrdenTecnico.MotivoRequerido =>
                        Results.BadRequest(resultado),

                    ResultadoCambioEstadoOrdenTecnico.EstadoNoConfigurado =>
                        Results.Conflict(resultado),

                    ResultadoCambioEstadoOrdenTecnico.Conflicto =>
                        Results.Conflict(resultado),

                    _ => Results.BadRequest(resultado)
                };
            })
            .RequireAuthorization(CadisaPolicies.TechnicianOnly);

        // ============================================
        // FIN DE LA NUEVA FUNCIONALIDAD
        // ============================================

        // ============================================
        // SPRINT 3 - RM-03-03
        // OBSERVACIONES Y EVIDENCIAS DEL TECNICO
        // ============================================

        // Historial de observaciones de la orden asignada.
        lectura.MapGet(
            "/{ordenCompletaId:int}/observaciones",
            async Task<IResult> (
                int ordenCompletaId,
                ClaimsPrincipal principal,
                IObservacionOrdenAD observaciones,
                CancellationToken cancellationToken) =>
            {
                if (!ObtenerUsuarioId(principal, out var usuarioId))
                    return Results.Forbid();

                var historial = await observaciones.ListarAsync(
                    ordenCompletaId, usuarioId, cancellationToken);

                return historial is null
                    ? Results.Forbid()
                    : Results.Ok(historial);
            })
            .RequireAuthorization(CadisaPolicies.TechnicianOnly);

        // Guardar texto, fecha y fotografias opcionales en una sola operacion.
        lectura.MapPost(
            "/{ordenCompletaId:int}/observaciones",
            async Task<IResult> (
                int ordenCompletaId,
                ClaimsPrincipal principal,
                IObservacionOrdenAD observaciones,
                HttpContext httpContext,
                IAntiforgery antiforgery,
                CancellationToken cancellationToken) =>
            {
                if (!await antiforgery.IsRequestValidAsync(httpContext))
                {
                    return Results.BadRequest(new
                    {
                        mensaje = "El token de seguridad no es válido."
                    });
                }

                if (!ObtenerUsuarioId(principal, out var usuarioId))
                    return Results.Forbid();

                if (!httpContext.Request.HasFormContentType ||
                    !httpContext.Request.ContentType!.StartsWith(
                        "multipart/form-data",
                        StringComparison.OrdinalIgnoreCase))
                {
                    return Results.BadRequest(new
                    {
                        mensaje = "Envíe los datos como multipart/form-data."
                    });
                }

                IFormCollection formulario;
                try
                {
                    formulario = await httpContext.Request.ReadFormAsync(
                        cancellationToken);
                }
                catch (InvalidDataException)
                {
                    return Results.BadRequest(new
                    {
                        mensaje = "No se pudo procesar el formulario o los archivos adjuntos. " +
                                  "Formatos permitidos: JPG, JPEG, PNG y WEBP; " +
                                  "máximo 5 MB por fotografía."
                    });
                }

                string texto = formulario["texto"].ToString().Trim();
                string fechaTexto = formulario["fechaObservacion"].ToString();

                if (texto.Length is 0 or > 3000)
                {
                    return Results.BadRequest(new
                    {
                        mensaje = "La observación debe contener entre 1 y 3000 caracteres."
                    });
                }

                if (!DateOnly.TryParseExact(
                        fechaTexto,
                        "yyyy-MM-dd",
                        CultureInfo.InvariantCulture,
                        DateTimeStyles.None,
                        out var fechaObservacion))
                {
                    return Results.BadRequest(new
                    {
                        mensaje = "Indique una fecha válida con formato AAAA-MM-DD."
                    });
                }

                const long tamanoMaximo = 5L * 1024 * 1024;
                const int maximoFotografias = 5;

                if (formulario.Files.Count > maximoFotografias)
                {
                    return Results.BadRequest(new
                    {
                        mensaje = "Se permiten hasta 5 fotografías por observación."
                    });
                }

                var fotografias = new List<FotoObservacionOrden>();

                foreach (var archivo in formulario.Files)
                {
                    string extension = Path.GetExtension(archivo.FileName)
                        .ToLowerInvariant();
                    string tipo = archivo.ContentType.ToLowerInvariant();

                    bool formatoPermitido = extension switch
                    {
                        ".jpg" or ".jpeg" => tipo == "image/jpeg",
                        ".png" => tipo == "image/png",
                        ".webp" => tipo == "image/webp",
                        _ => false
                    };

                    if (archivo.Name != "fotografias" ||
                        !formatoPermitido ||
                        archivo.Length is <= 0 or > tamanoMaximo ||
                        Path.GetFileName(archivo.FileName).Length > 255)
                    {
                        return Results.BadRequest(new
                        {
                            mensaje = "Fotografía no permitida. Formatos: JPG, JPEG, " +
                                      "PNG y WEBP; tamaño máximo: 5 MB por archivo."
                        });
                    }

                    await using var contenido = new MemoryStream();
                    await archivo.CopyToAsync(contenido, cancellationToken);

                    fotografias.Add(new FotoObservacionOrden
                    {
                        NombreArchivo = archivo.FileName,
                        TipoContenido = tipo,
                        Contenido = contenido.ToArray()
                    });
                }

                try
                {
                    // El acceso a datos comprueba que la orden está asignada
                    // y valida las firmas reales de los archivos antes de guardar.
                    var resultado = await observaciones.RegistrarAsync(
                        ordenCompletaId,
                        usuarioId,
                        texto,
                        fechaObservacion,
                        fotografias,
                        cancellationToken);

                    return resultado is null
                        ? Results.Forbid()
                        : Results.Created(
                            $"/api/ordenes/{ordenCompletaId}/observaciones",
                            resultado);
                }
                catch (ArgumentException exception)
                {
                    return Results.BadRequest(new
                    {
                        mensaje = exception.Message
                    });
                }
            })
            .RequireAuthorization(CadisaPolicies.TechnicianOnly);

        // Fotografias privadas; cada descarga verifica la asignacion.
        lectura.MapGet(
            "/{ordenCompletaId:int}/observaciones/fotos/{fotoId:int}",
            async Task<IResult> (
                int ordenCompletaId,
                int fotoId,
                ClaimsPrincipal principal,
                IObservacionOrdenAD observaciones,
                CancellationToken cancellationToken) =>
            {
                if (!ObtenerUsuarioId(principal, out var usuarioId))
                    return Results.Forbid();

                var foto = await observaciones.ObtenerFotoAsync(
                    ordenCompletaId,
                    fotoId,
                    usuarioId,
                    cancellationToken);

                if (foto is null)
                    return Results.NotFound(new
                    {
                        mensaje = "Fotografía no encontrada o sin acceso."
                    });

                if (foto.TipoContenido is not (
                        "image/jpeg" or "image/png" or "image/webp"))
                {
                    return Results.BadRequest(new
                    {
                        mensaje = "La fotografía almacenada tiene un tipo no permitido."
                    });
                }

                return Results.File(
                    foto.Contenido,
                    contentType: foto.TipoContenido,
                    enableRangeProcessing: false);
            })
            .RequireAuthorization(CadisaPolicies.TechnicianOnly);

        // Estados de las órdenes.
        lectura.MapGet(
            "/estados",
            async Task<IResult> (
                CadisaDbContext db,
                CancellationToken cancellationToken) =>
            {
                var estados = await (
                    from estado in db.Estados.AsNoTracking()
                    join categoria in db.StateCategories.AsNoTracking()
                        on estado.CategoriaEstadoID equals categoria.Id
                    where categoria.Name == "Ordenes"
                    orderby estado.EstadoID
                    select estado.NombreEstado
                ).ToListAsync(cancellationToken);

                return Results.Ok(estados);
            });

        // Buscar orden por número.
        gestion.MapGet(
            "/buscar",
            async Task<IResult> (
                string? numeroOrden,
                MostrarOrdenServicioLogica logica,
                CancellationToken cancellationToken) =>
            {
                if (string.IsNullOrWhiteSpace(numeroOrden))
                {
                    return Results.BadRequest(new
                    {
                        mensaje = "Indique el número de orden."
                    });
                }

                var orden = await logica.BuscarPorNumeroAsync(
                    numeroOrden.Trim(),
                    cancellationToken);

                return orden is null
                    ? Results.NotFound(new
                    {
                        mensaje = "No se encontró la orden."
                    })
                    : Results.Ok(orden);
            });

        // Técnicos disponibles.
        gestion.MapGet(
            "/tecnicos-disponibles",
            async Task<IResult> (
                CadisaDbContext db,
                CancellationToken cancellationToken) =>
            {
                var tecnicos = await (
                    from usuario in db.Users.AsNoTracking()
                    join rol in db.Roles.AsNoTracking()
                        on usuario.RoleId equals rol.Id
                    where usuario.EmployeeId != null
                    orderby usuario.Name
                    select new
                    {
                        empleadoId = usuario.EmployeeId!.Value,
                        nombre = usuario.Name
                    }
                ).ToListAsync(cancellationToken);

                return Results.Ok(tecnicos);
            });

        // Crear orden.
        gestion.MapPost(
            "/",
            async Task<IResult> (
                CrearOrdenServicioRequest request,
                CrearOrdenServicioLogica logica,
                HttpContext httpContext,
                IAntiforgery antiforgery,
                CancellationToken cancellationToken) =>
            {
                if (!await antiforgery.IsRequestValidAsync(
                    httpContext))
                {
                    return Results.BadRequest(new
                    {
                        mensaje = "El token de seguridad no es válido."
                    });
                }

                var resultado = await logica.CrearAsync(
                    request,
                    cancellationToken);

                if (!resultado.Exitoso)
                    return Results.BadRequest(resultado);

                return Results.Created(
                    $"/api/ordenes/{resultado.OrdenCompletaID}",
                    resultado);
            });

        // Modificar orden.
        gestion.MapPut(
            "/{ordenCompletaId:int}",
            async Task<IResult> (
                int ordenCompletaId,
                ActualizarOrdenServicioRequest request,
                ClaimsPrincipal principal,
                ModificarOrdenServicioLogica logica,
                HttpContext httpContext,
                IAntiforgery antiforgery,
                CancellationToken cancellationToken) =>
            {
                if (!await antiforgery.IsRequestValidAsync(
                    httpContext))
                {
                    return Results.BadRequest(new
                    {
                        mensaje = "El token de seguridad no es válido."
                    });
                }

                if (!int.TryParse(
                    principal.FindFirstValue(
                        ClaimTypes.NameIdentifier),
                    NumberStyles.None,
                    CultureInfo.InvariantCulture,
                    out var usuarioId))
                {
                    return Results.Forbid();
                }

                var resultado = await logica.ActualizarAsync(
                    ordenCompletaId,
                    request,
                    usuarioId,
                    cancellationToken);

                return resultado.EstadoResultado switch
                {
                    EstadoResultadoActualizarOrden.Actualizada =>
                        Results.Ok(resultado.Respuesta),

                    EstadoResultadoActualizarOrden.NoEncontrada =>
                        Results.NotFound(new
                        {
                            mensaje = resultado.Mensaje
                        }),

                    EstadoResultadoActualizarOrden.NoEditable =>
                        Results.Conflict(new
                        {
                            mensaje = resultado.Mensaje
                        }),

                    _ => Results.BadRequest(new
                    {
                        mensaje = resultado.Mensaje,
                        errores = resultado.Errores
                    })
                };
            });

        // Asignar o reasignar técnico.
        gestion.MapPost(
            "/{ordenCompletaId:int}/asignar-tecnico",
            async Task<IResult> (
                int ordenCompletaId,
                AsignarTecnicoRequest request,
                ClaimsPrincipal principal,
                MostrarOrdenServicioLogica logica,
                HttpContext httpContext,
                IAntiforgery antiforgery,
                CancellationToken cancellationToken) =>
            {
                if (!await antiforgery.IsRequestValidAsync(
                    httpContext))
                {
                    return Results.BadRequest(new
                    {
                        mensaje = "El token de seguridad no es válido."
                    });
                }

                if (!int.TryParse(
                    principal.FindFirstValue(
                        ClaimTypes.NameIdentifier),
                    NumberStyles.None,
                    CultureInfo.InvariantCulture,
                    out var usuarioId))
                {
                    return Results.Forbid();
                }

                var resultado = await logica.AsignarTecnicoAsync(
                    ordenCompletaId,
                    request,
                    usuarioId,
                    cancellationToken);

                if (!resultado.Exitoso)
                    return Results.BadRequest(resultado);

                return Results.Ok(resultado);
            });

        // Consultar orden para exportación.
        lectura.MapGet(
            "/{ordenId:int}",
            async Task<IResult> (
                int ordenId,
                ExportarOrdenServicioLogica logica,
                CancellationToken cancellationToken) =>
            {
                var orden = await logica.ObtenerAsync(
                    ordenId,
                    cancellationToken);

                return orden is null
                    ? Results.NotFound(new
                    {
                        mensaje = "La orden no existe."
                    })
                    : Results.Ok(orden);
            })
            .RequireAuthorization(CadisaPolicies.AdministratorOnly);

        // Exportar orden a PDF.
        lectura.MapGet(
            "/{ordenId:int}/exportar",
            async Task<IResult> (
                int ordenId,
                ExportarOrdenServicioLogica logica,
                IOrdenPdfGenerator pdfGenerator,
                HttpContext http,
                CadisaDbContext db,
                CancellationToken cancellationToken) =>
            {
                var orden = await logica.ObtenerAsync(
                    ordenId,
                    cancellationToken);

                if (orden is null)
                {
                    return Results.NotFound(new
                    {
                        mensaje = "La orden no existe."
                    });
                }

                var pdf = pdfGenerator.Generar(orden);

                db.SecurityAudits.Add(new SecurityAudit
                {
                    UserId = int.Parse(
                        http.User.FindFirstValue(
                            ClaimTypes.NameIdentifier)!,
                        CultureInfo.InvariantCulture),

                    Event = "OrdenExportada",
                    Detail = $"OrdenId={ordenId};Formato=PDF"
                });

                await db.SaveChangesAsync(cancellationToken);

                return Results.File(
                    pdf,
                    contentType: "application/pdf",
                    fileDownloadName: $"orden-{orden.Numero}.pdf");
            })
            .RequireAuthorization(CadisaPolicies.AdministratorOnly);

        // Generar factura.
        gestion.MapPost(
            "/{ordenCompletaId:int}/generar-factura",
            async Task<IResult> (
                int ordenCompletaId,
                ClaimsPrincipal principal,
                IGenerarFacturaAD ad,
                HttpContext httpContext,
                IAntiforgery antiforgery,
                CancellationToken cancellationToken) =>
            {
                if (!await antiforgery.IsRequestValidAsync(
                    httpContext))
                {
                    return Results.BadRequest(new
                    {
                        mensaje = "El token de seguridad no es válido."
                    });
                }

                if (!int.TryParse(
                    principal.FindFirstValue(
                        ClaimTypes.NameIdentifier),
                    NumberStyles.None,
                    CultureInfo.InvariantCulture,
                    out var usuarioId))
                {
                    return Results.Forbid();
                }

                var res = await ad.GenerarAsync(
                    ordenCompletaId,
                    usuarioId,
                    cancellationToken);

                if (res.Exitoso)
                {
                    return Results.Created(
                        $"/api/facturas/{res.FacturaID}",
                        new
                        {
                            facturaId = res.FacturaID,
                            numeroFactura = res.NumeroFactura,
                            mensaje = "Factura generada exitosamente."
                        });
                }

                if (res.EsDuplicado)
                {
                    return Results.Conflict(new
                    {
                        mensaje = res.Mensaje,
                        facturaId = res.FacturaExistenteID,
                        numeroFactura = res.NumeroFactura,
                        urlConsulta =
                            $"/api/facturas/{res.FacturaExistenteID}"
                    });
                }

                return Results.BadRequest(new
                {
                    mensaje = res.Mensaje
                });
            });

        // Consultar factura.
        lectura.MapGet(
            "/facturas/{facturaId:int}",
            async Task<IResult> (
                int facturaId,
                CadisaDbContext db,
                CancellationToken cancellationToken) =>
            {
                var factura = await db.Facturas
                    .Include(f => f.Detalles)
                    .AsNoTracking()
                    .FirstOrDefaultAsync(
                        f => f.FacturaID == facturaId,
                        cancellationToken);

                if (factura is null)
                {
                    return Results.NotFound(new
                    {
                        mensaje = "La factura no existe."
                    });
                }

                return Results.Ok(new
                {
                    facturaId = factura.FacturaID,
                    numeroFactura = factura.NumeroFactura,
                    fechaEmision = factura.FechaEmision,
                    estado = factura.Estado,
                    subtotal = factura.Subtotal,
                    impuestos = factura.Impuestos,
                    total = factura.Total,
                    saldoPendiente = factura.SaldoPendiente,

                    detalles = factura.Detalles.Select(d => new
                    {
                        descripcion = d.Descripcion,
                        cantidad = d.Cantidad,
                        precioUnitario = d.PrecioUnitario,
                        subtotalLinea = d.SubtotalLinea
                    }).ToList()
                });
            });

        // Registrar pagos.
        gestion.MapPost(
            "/facturas/{facturaId:int}/pagos",
            async Task<IResult> (
                int facturaId,
                RegistrarPagoRequest request,
                ClaimsPrincipal principal,
                IRegistrarPagoAD ad,
                HttpContext httpContext,
                IAntiforgery antiforgery,
                CancellationToken cancellationToken) =>
            {
                if (!await antiforgery.IsRequestValidAsync(
                    httpContext))
                {
                    return Results.BadRequest(new
                    {
                        mensaje = "El token de seguridad no es válido."
                    });
                }

                if (!int.TryParse(
                    principal.FindFirstValue(
                        ClaimTypes.NameIdentifier),
                    out var usuarioId))
                {
                    return Results.Forbid();
                }

                var res = await ad.RegistrarAsync(
                    facturaId,
                    request,
                    usuarioId,
                    cancellationToken);

                if (res.Exitoso)
                    return Results.Ok(res);

                return Results.BadRequest(new
                {
                    mensaje = res.Mensaje
                });
            });
    }

    private static bool ObtenerUsuarioId(
        ClaimsPrincipal principal,
        out int usuarioId) =>
        int.TryParse(
            principal.FindFirstValue(ClaimTypes.NameIdentifier),
            NumberStyles.None,
            CultureInfo.InvariantCulture,
            out usuarioId);

    private static bool PaginaValida(
        ObtenerOrdenServicioRequest request) =>
        request.Pagina > 0
        && request.TamanoPagina is > 0 and <= TamanoPaginaMaximo
        && (long)(request.Pagina - 1)
            * request.TamanoPagina <= int.MaxValue;

    // Identificar al empleado desde la sesión.
    private static async Task<(bool Prohibido, int? EmpleadoId)>
        ResolverTecnicoAsync(
            ClaimsPrincipal principal,
            MostrarOrdenServicioLogica logica,
            CancellationToken cancellationToken)
    {
        if (!principal.IsInRole(CadisaRoles.Tecnico))
            return (false, null);

        if (!int.TryParse(
            principal.FindFirstValue(
                ClaimTypes.NameIdentifier),
            NumberStyles.None,
            CultureInfo.InvariantCulture,
            out var usuarioId))
        {
            return (true, null);
        }

        var empleadoId = await logica.ObtenerEmpleadoIdAsync(
            usuarioId,
            cancellationToken);

        return (empleadoId is null, empleadoId);
    }
}


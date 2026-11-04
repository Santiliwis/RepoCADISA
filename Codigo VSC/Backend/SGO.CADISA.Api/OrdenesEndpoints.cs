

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

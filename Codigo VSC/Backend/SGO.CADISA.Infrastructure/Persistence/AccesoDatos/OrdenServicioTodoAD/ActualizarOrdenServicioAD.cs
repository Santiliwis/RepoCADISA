using System.Globalization;
using System.Data;
using Microsoft.EntityFrameworkCore;
using SGO.CADISA.Application.Agenda;
using SGO.CADISA.Application.InterfazAD;
using SGO.CADISA.Application.Objetos;

namespace SGO.CADISA.Infrastructure.Persistence.AccesoDatos;

public sealed class ActualizarOrdenServicioAD(
    CadisaDbContext dbContext) : IActualizarOrdenServicioAD
{
    private sealed record DetalleAnterior(int? ServicioID, decimal? Cantidad);

    public async Task<ResultadoActualizarOrdenServicio> ActualizarAsync(
        int ordenCompletaId,
        ActualizarOrdenServicioRequest request,
        int usuarioId,
        CancellationToken cancellationToken = default)
    {
        await using var transaction = await dbContext.Database.BeginTransactionAsync(
            IsolationLevel.Serializable,
            cancellationToken);

        var orden = await dbContext.OrdenesCompletas
            .FirstOrDefaultAsync(
                item => item.OrdenCompletaID == ordenCompletaId,
                cancellationToken);

        if (orden is null)
        {
            return new ResultadoActualizarOrdenServicio
            {
                EstadoResultado = EstadoResultadoActualizarOrden.NoEncontrada,
                Mensaje = "No se encontró la orden de servicio."
            };
        }

        var estadoActual = await (
            from estado in dbContext.Estados.AsNoTracking()
            join categoria in dbContext.StateCategories.AsNoTracking()
                on estado.CategoriaEstadoID equals categoria.Id
            where estado.EstadoID == orden.EstadoID
                  && categoria.Name == "Ordenes"
            select estado
        ).FirstOrDefaultAsync(cancellationToken);

        // Permitimos editar si está Pendiente o si el usuario está intentando cambiarla a Finalizada
        var estadosEditables = new[] { "Pendiente", "Asignada", "Reprogramada" };
        if (estadoActual is null
            || !estadosEditables.Contains(estadoActual.NombreEstado, StringComparer.OrdinalIgnoreCase))
        {
            return new ResultadoActualizarOrdenServicio
            {
                EstadoResultado = EstadoResultadoActualizarOrden.NoEditable,
                Mensaje = "La orden no admite cambios en su estado actual."
            };
        }

        if (request.HoraInicio < TimeSpan.Zero || request.HoraInicio >= TimeSpan.FromDays(1))
        {
            return Invalida("horaInicio", "La hora debe estar dentro del día.");
        }

        if (orden.Fecha?.Date != request.FechaServicio.Date
            && FeriadosCostaRica.ObtenerFeriado(DateOnly.FromDateTime(request.FechaServicio)) is { } feriado)
        {
            return Invalida("fechaServicio", $"No se pueden programar órdenes en días feriados ({feriado}).");
        }

        var errores = new Dictionary<string, string[]>();
        var clienteId = orden.ClienteID;
        var direccionPertenece = clienteId.HasValue
            && await dbContext.Clientes.AsNoTracking().AnyAsync(
                cliente => cliente.ClienteID == clienteId.Value
                    && cliente.DireccionID == request.DireccionID,
                cancellationToken);

        if (!direccionPertenece && clienteId.HasValue)
        {
            direccionPertenece = await dbContext.CustomerAddressLinks.AsNoTracking()
                .AnyAsync(link => link.CustomerId == clienteId.Value && link.AddressId == request.DireccionID, cancellationToken);
        }

        if (!direccionPertenece && orden.EmpresaID.HasValue)
        {
            direccionPertenece = await dbContext.Empresas.AsNoTracking()
                .AnyAsync(empresa => empresa.EmpresaID == orden.EmpresaID.Value && empresa.DireccionID == request.DireccionID, cancellationToken);
        }

        if (!direccionPertenece)
        {
            errores["direccionID"] = ["La dirección no pertenece al cliente de la orden."];
        }

        var estadoActivoServicioId = await (
            from estado in dbContext.Estados.AsNoTracking()
            join categoria in dbContext.StateCategories.AsNoTracking()
                on estado.CategoriaEstadoID equals categoria.Id
            where categoria.Name == "Servicios" && estado.NombreEstado == "Activo"
            select (int?)estado.EstadoID
        ).FirstOrDefaultAsync(cancellationToken);

        if (!estadoActivoServicioId.HasValue)
        {
            return Invalida("servicios", "No se encontró el estado Activo para los servicios.");
        }

        var servicioIds = request.Servicios.Select(d => d.ServicioID).Distinct().ToArray();
        var servicios = await dbContext.Servicios.AsNoTracking()
            .Where(s => servicioIds.Contains(s.ServicioID) && s.EstadoID == estadoActivoServicioId.Value)
            .ToDictionaryAsync(s => s.ServicioID, cancellationToken);

        for (var index = 0; index < request.Servicios.Count; index++)
        {
            if (!servicios.ContainsKey(request.Servicios[index].ServicioID))
            {
                errores[$"servicios[{index}].servicioID"] = ["El servicio no existe o no está activo."];
            }
        }

        if (errores.Count > 0)
        {
            return new ResultadoActualizarOrdenServicio
            {
                EstadoResultado = EstadoResultadoActualizarOrden.Invalida,
                Mensaje = "No se pudo actualizar la orden. Revise los campos indicados.",
                Errores = errores
            };
        }

        var detallesAnteriores = await (from relacion in dbContext.OrdenesMedias.AsNoTracking()
                                        join detalle in dbContext.OrdenesUnitarias.AsNoTracking() on relacion.OrdenUnitariaID equals detalle.OrdenUnitariaID
                                        where relacion.OrdenCompletaID == ordenCompletaId
                                        orderby detalle.OrdenUnitariaID
                                        select new DetalleAnterior(detalle.ServicioID, detalle.Cantidad)).ToListAsync(cancellationToken);

        var montoEstimado = request.Servicios.Sum(detalle =>
        {
            var servicio = servicios[detalle.ServicioID];
            var subtotal = detalle.Cantidad * servicio.PrecioBase;
            return subtotal + subtotal * (servicio.Impuesto / 100m);
        });

        // Estado elegido en «Modificar orden».
        var estadoFinalId = estadoActual.EstadoID;
        var estadoFinalNombre = estadoActual.NombreEstado;

        if (!string.IsNullOrWhiteSpace(request.Estado) && !string.Equals(estadoActual.NombreEstado, request.Estado, StringComparison.OrdinalIgnoreCase))
        {
            var nuevoEstadoDb = await (
                from estado in dbContext.Estados.AsNoTracking()
                join categoria in dbContext.StateCategories.AsNoTracking() on estado.CategoriaEstadoID equals categoria.Id
                where categoria.Name == "Ordenes" && estado.NombreEstado == request.Estado
                select estado
            ).FirstOrDefaultAsync(cancellationToken);

            if (nuevoEstadoDb is not null)
            {
                estadoFinalId = nuevoEstadoDb.EstadoID;
                estadoFinalNombre = nuevoEstadoDb.NombreEstado;
            }
            else
            {
                return Invalida("estado", $"El estado '{request.Estado}' no existe en la base de datos.");
            }
        }

        // DEF-02: si la orden ya tiene técnico y cambia el horario o la duración, el nuevo
        // intervalo no puede cruzarse con otra orden del mismo técnico.
        var cambiaHorario = orden.Fecha?.Date != request.FechaServicio.Date
            || orden.HoraInicio != request.HoraInicio
            || !detallesAnteriores
                .Select(d => (d.ServicioID, Cantidad: d.Cantidad ?? 0))
                .SequenceEqual(request.Servicios.Select(d => ((int?)d.ServicioID, d.Cantidad)));
        if (cambiaHorario)
        {
            var asignacion = await dbContext.TechnicianOrders.AsNoTracking()
                .FirstOrDefaultAsync(a => a.OrderId == ordenCompletaId, cancellationToken);
            if (asignacion is not null)
            {
                var duracion = DisponibilidadTecnicosCalculator.CalcularDuracionOrden(
                    request.Servicios
                        .Select(d => (servicios[d.ServicioID].TiempoEstimado, d.Cantidad))
                        .ToList());
                var ocupaciones = await OcupacionTecnicoAD.CargarAsync(
                    dbContext, asignacion.EmployeeId, request.FechaServicio, ordenCompletaId, cancellationToken);
                var choque = DisponibilidadTecnicosCalculator.BuscarChoque(
                    ocupaciones, request.FechaServicio.Date + request.HoraInicio, duracion);
                if (choque is not null)
                {
                    return Invalida("horaInicio", OcupacionTecnicoAD.MensajeChoque(choque));
                }
            }
        }

        var direccionAnterior = orden.DireccionID;
        var fechaAnterior = orden.Fecha;
        var horaAnterior = orden.HoraInicio;
        var descripcionAnterior = orden.Descripcion;
        var montoAnterior = orden.MontoEstimado;

        orden.DireccionID = request.DireccionID;
        orden.Fecha = request.FechaServicio.Date;
        orden.HoraInicio = request.HoraInicio;
        orden.Descripcion = request.Observaciones.Trim();
        orden.MontoEstimado = montoEstimado;
        orden.EstadoID = estadoFinalId; // Guardamos el estado final

        var relacionesAnteriores = await dbContext.OrdenesMedias
            .Where(relacion => relacion.OrdenCompletaID == ordenCompletaId)
            .ToListAsync(cancellationToken);
        var idsDetalleAnterior = relacionesAnteriores.Select(r => r.OrdenUnitariaID).ToArray();

        dbContext.OrdenesMedias.RemoveRange(relacionesAnteriores);
        await dbContext.SaveChangesAsync(cancellationToken);

        var lineasAnteriores = await dbContext.OrdenesUnitarias
            .Where(detalle => idsDetalleAnterior.Contains(detalle.OrdenUnitariaID))
            .ToListAsync(cancellationToken);
        dbContext.OrdenesUnitarias.RemoveRange(lineasAnteriores);

        // (Quitamos la validación de fecha que borraba técnicos, para evitar fallos)

        await dbContext.SaveChangesAsync(cancellationToken);

        var nuevasLineas = request.Servicios.Select(detalle =>
        {
            var servicio = servicios[detalle.ServicioID];
            return new OrdenUnitaria
            {
                ServicioID = servicio.ServicioID,
                Fecha = request.FechaServicio.Date,
                Cantidad = detalle.Cantidad,
                PrecioUnitarioAplicado = servicio.PrecioBase,
                ImpuestoAplicado = servicio.Impuesto
            };
        }).ToList();

        dbContext.OrdenesUnitarias.AddRange(nuevasLineas);
        await dbContext.SaveChangesAsync(cancellationToken);
        dbContext.OrdenesMedias.AddRange(nuevasLineas.Select(detalle =>
            new OrdenMedia
            {
                OrdenCompletaID = ordenCompletaId,
                OrdenUnitariaID = detalle.OrdenUnitariaID
            }));

        if (estadoFinalId != estadoActual.EstadoID)
        {
            dbContext.OrderStatusHistory.Add(new OrderStatusHistory
            {
                OrderId = ordenCompletaId,
                PreviousStatusId = estadoActual.EstadoID,
                NewStatusId = estadoFinalId,
                Reason = "Cambio de estado manual",
                UserId = usuarioId,
                ChangedAtUtc = DateTime.UtcNow
            });
        }

        // RQNF-013: registrar valores anteriores y nuevos de cada campo que cambió.
        // La bitácora permite 200 caracteres por registro: los valores extensos
        // se dividen en partes numeradas para evitar pérdidas por truncamiento.
        var cambiosAuditoria = new List<(string Campo, string Anterior, string Nuevo)>();
        AgregarCambioAuditoria(cambiosAuditoria, "Estado", estadoActual.NombreEstado, estadoFinalNombre);
        AgregarCambioAuditoria(cambiosAuditoria, "DireccionID",
            direccionAnterior?.ToString(CultureInfo.InvariantCulture),
            request.DireccionID.ToString(CultureInfo.InvariantCulture));
        AgregarCambioAuditoria(cambiosAuditoria, "Fecha",
            fechaAnterior?.ToString("yyyy-MM-dd", CultureInfo.InvariantCulture),
            request.FechaServicio.Date.ToString("yyyy-MM-dd", CultureInfo.InvariantCulture));
        AgregarCambioAuditoria(cambiosAuditoria, "HoraInicio",
            horaAnterior?.ToString("c", CultureInfo.InvariantCulture),
            request.HoraInicio.ToString("c", CultureInfo.InvariantCulture));
        AgregarCambioAuditoria(cambiosAuditoria, "Descripcion",
            descripcionAnterior, request.Observaciones.Trim());
        AgregarCambioAuditoria(cambiosAuditoria, "Monto",
            montoAnterior?.ToString("F2", CultureInfo.InvariantCulture),
            montoEstimado.ToString("F2", CultureInfo.InvariantCulture));
        AgregarCambioAuditoria(cambiosAuditoria, "Servicios",
            FormatearServicios(detallesAnteriores.Select(d => (d.ServicioID, d.Cantidad ?? 0m))),
            FormatearServicios(request.Servicios.Select(d => ((int?)d.ServicioID, d.Cantidad))));

        var fechaAuditoriaUtc = DateTime.UtcNow;
        if (cambiosAuditoria.Count == 0)
        {
            dbContext.SecurityAudits.Add(new SecurityAudit
            {
                ActorUserId = usuarioId,
                Event = "OrdenActualizada",
                Detail = ReglasBitacoraAuditoria.NormalizarDetalle(
                    $"Entidad=Orden;OrdenID={ordenCompletaId};Numero={orden.NumeroOrden};SinCambios"),
                AtUtc = fechaAuditoriaUtc
            });
        }
        else
        {
            foreach (var cambio in cambiosAuditoria)
            {
                foreach (var detalle in DetallesAuditoriaCambio(
                    ordenCompletaId, orden.NumeroOrden, cambio.Campo, cambio.Anterior, cambio.Nuevo))
                {
                    dbContext.SecurityAudits.Add(new SecurityAudit
                    {
                        ActorUserId = usuarioId,
                        Event = "OrdenActualizada",
                        Detail = detalle,
                        AtUtc = fechaAuditoriaUtc
                    });
                }
            }
        }

        await dbContext.SaveChangesAsync(cancellationToken);
        await transaction.CommitAsync(cancellationToken);

        var cambios = new List<CambioOrdenServicioResponse>();
        AgregarCambio(cambios, "estado", estadoActual.NombreEstado, estadoFinalNombre);

        return new ResultadoActualizarOrdenServicio
        {
            EstadoResultado = EstadoResultadoActualizarOrden.Actualizada,
            Mensaje = "La orden fue actualizada.",
            Respuesta = new ActualizarOrdenServicioResponse
            {
                Mensaje = "La orden fue actualizada.",
                Estado = estadoFinalNombre,
                Cambios = cambios
            }
        };
    }

    private static void AgregarCambioAuditoria(
        List<(string Campo, string Anterior, string Nuevo)> cambios,
        string campo,
        string? anterior,
        string? nuevo)
    {
        var valorAnterior = anterior ?? "<NULL>";
        var valorNuevo = nuevo ?? "<NULL>";
        if (!string.Equals(valorAnterior, valorNuevo, StringComparison.Ordinal))
        {
            cambios.Add((campo, valorAnterior, valorNuevo));
        }
    }

    private static string FormatearServicios(IEnumerable<(int? ServicioId, decimal Cantidad)> lineas) =>
        string.Join(",", lineas
            .OrderBy(linea => linea.ServicioId)
            .ThenBy(linea => linea.Cantidad)
            .Select(linea => string.Create(
                CultureInfo.InvariantCulture,
                $"{linea.ServicioId}:{linea.Cantidad}")));

    private static IEnumerable<string> DetallesAuditoriaCambio(
        int ordenId,
        string? numeroOrden,
        string campo,
        string anterior,
        string nuevo)
    {
        // Cada registro conserva la identidad de la orden. Un cambio extenso
        // genera varias filas consecutivas con un número de parte.
        // Se conserva el número de orden para las búsquedas, sin comprometer el límite.
        var numero = numeroOrden is { Length: > 0 and <= 30 }
            ? $"Numero={numeroOrden};"
            : string.Empty;
        var prefijo = $"Entidad=Orden;OrdenID={ordenId};{numero}Campo={campo};";
        var anteriorEscapado = EscaparAuditoria(anterior);
        var nuevoEscapado = EscaparAuditoria(nuevo);
        var detalle = $"{prefijo}Anterior={anteriorEscapado};Nuevo={nuevoEscapado}";

        if (detalle.Length <= ReglasBitacoraAuditoria.LargoMaximoDetalle)
        {
            yield return detalle;
            yield break;
        }

        foreach (var parte in DividirValorAuditoria(prefijo, "Anterior", anteriorEscapado))
            yield return parte;

        foreach (var parte in DividirValorAuditoria(prefijo, "Nuevo", nuevoEscapado))
            yield return parte;
    }

    private static IEnumerable<string> DividirValorAuditoria(
        string prefijo,
        string etiqueta,
        string valor)
    {
        var indice = 0;
        var numeroParte = 1;
        do
        {
            var encabezado = $"{prefijo}{etiqueta}Parte={numeroParte};Valor=";
            var espacio = ReglasBitacoraAuditoria.LargoMaximoDetalle - encabezado.Length;
            if (espacio <= 0)
                throw new InvalidOperationException("No hay espacio disponible para el detalle de auditoría.");

            var longitud = Math.Min(espacio, valor.Length - indice);
            // No dividir un carácter Unicode representado por dos unidades UTF-16.
            if (indice + longitud < valor.Length
                && longitud > 1
                && char.IsHighSurrogate(valor[indice + longitud - 1])
                && char.IsLowSurrogate(valor[indice + longitud]))
            {
                longitud--;
            }
            yield return string.Concat(encabezado, valor.AsSpan(indice, longitud));
            indice += longitud;
            numeroParte++;
        }
        while (indice < valor.Length);
    }

    private static string EscaparAuditoria(string valor) => valor
        .Replace("\\", "\\\\", StringComparison.Ordinal)
        .Replace(";", "\\;", StringComparison.Ordinal)
        .Replace("\r", "\\r", StringComparison.Ordinal)
        .Replace("\n", "\\n", StringComparison.Ordinal);

    private static ResultadoActualizarOrdenServicio Invalida(string campo, string mensaje) =>
        new()
        {
            EstadoResultado = EstadoResultadoActualizarOrden.Invalida,
            Mensaje = "No se pudo actualizar la orden.",
            Errores = new Dictionary<string, string[]> { [campo] = [mensaje] }
        };

    private static void AgregarCambio<T>(List<CambioOrdenServicioResponse> cambios, string campo, T? anterior, T? nuevo)
    {
        var anteriorTexto = Convert.ToString(anterior, CultureInfo.InvariantCulture) ?? string.Empty;
        var nuevoTexto = Convert.ToString(nuevo, CultureInfo.InvariantCulture) ?? string.Empty;
        if (!string.Equals(anteriorTexto, nuevoTexto, StringComparison.Ordinal))
        {
            cambios.Add(new CambioOrdenServicioResponse { Campo = campo, ValorAnterior = anteriorTexto, ValorNuevo = nuevoTexto });
        }
    }
}

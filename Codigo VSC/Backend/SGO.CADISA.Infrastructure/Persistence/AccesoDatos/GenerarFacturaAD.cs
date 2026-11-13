using System.Globalization;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Logging;
using SGO.CADISA.Application.InterfazAD;
using SGO.CADISA.Application.Objetos;

namespace SGO.CADISA.Infrastructure.Persistence.AccesoDatos;

public class GenerarFacturaAD : IGenerarFacturaAD
{
    private static readonly Action<ILogger, int, Exception?> LogErrorFactura =
        LoggerMessage.Define<int>(
            LogLevel.Error,
            new EventId(1, nameof(GenerarFacturaAD)),
            "No se pudo generar la factura de la orden {OrdenCompletaId}.");

    private readonly CadisaDbContext _dbContext;
    private readonly ILogger<GenerarFacturaAD> _logger;

    public GenerarFacturaAD(CadisaDbContext dbContext, ILogger<GenerarFacturaAD> logger)
    {
        _dbContext = dbContext;
        _logger = logger;
    }

    public async Task<GenerarFacturaResponse> GenerarAsync(
        int ordenCompletaId,
        int usuarioId,
        CancellationToken cancellationToken)
    {
        await using var transaction =
            await _dbContext.Database.BeginTransactionAsync(cancellationToken);

        try
        {
            // Una sola factura a la vez: evita números repetidos y dos facturas
            // activas para la misma orden cuando dos usuarios generan al mismo tiempo.
            // El bloqueo se libera al terminar la transacción.
            await _dbContext.Database.ExecuteSqlRawAsync(
                "EXEC sp_getapplock @Resource = N'SGO-CADISA-Facturacion', " +
                "@LockMode = N'Exclusive', @LockOwner = N'Transaction', @LockTimeout = 15000;",
                cancellationToken);

            var orden = await _dbContext.OrdenesCompletas
                .AsNoTracking()
                .FirstOrDefaultAsync(
                    o => o.OrdenCompletaID == ordenCompletaId,
                    cancellationToken);

            if (orden == null)
                return Error("La orden no existe.");

            // Validar por nombre y categoría, no por ID fijo.
            var nombreEstado = await (
                from estado in _dbContext.Estados.AsNoTracking()
                join categoria in _dbContext.StateCategories.AsNoTracking()
                    on estado.CategoriaEstadoID equals categoria.Id
                where estado.EstadoID == orden.EstadoID
                      && categoria.Name == "Ordenes"
                select estado.NombreEstado
            ).FirstOrDefaultAsync(cancellationToken);

            if (!EstadosOrden.EsFacturable(nombreEstado))
                return Error(
                    $"La orden está {nombreEstado ?? "sin estado"}. " +
                    "Solo se puede facturar una orden Finalizada.");

            if (orden.ClienteID is not > 0)
                return Error("La orden no tiene cliente asociado.");

            var facturaActiva = await _dbContext.Facturas
                .AsNoTracking()
                .FirstOrDefaultAsync(
                    f => f.OrdenCompletaID == ordenCompletaId
                         && f.Estado != ReglasFacturacion.EstadoAnulada,
                    cancellationToken);

            if (facturaActiva != null)
            {
                return new GenerarFacturaResponse
                {
                    Exitoso = false,
                    EsDuplicado = true,
                    FacturaExistenteID = facturaActiva.FacturaID,
                    NumeroFactura = facturaActiva.NumeroFactura,
                    Mensaje = $"La orden ya tiene la factura {facturaActiva.NumeroFactura}."
                };
            }

            var lineas = await (
                from relacion in _dbContext.OrdenesMedias
                join detalle in _dbContext.OrdenesUnitarias
                    on relacion.OrdenUnitariaID equals detalle.OrdenUnitariaID
                join servicio in _dbContext.Servicios
                    on detalle.ServicioID equals servicio.ServicioID
                where relacion.OrdenCompletaID == ordenCompletaId
                orderby detalle.OrdenUnitariaID
                select new LineaFactura(
                    servicio.Nombre,
                    detalle.Cantidad ?? 0,
                    detalle.PrecioUnitarioAplicado ?? 0,
                    detalle.ImpuestoAplicado ?? 0)
            ).ToListAsync(cancellationToken);

            var totales = ReglasFacturacion.CalcularTotales(lineas);
            var errorDetalle = ReglasFacturacion.ValidarDetalle(totales);
            if (errorDetalle is not null)
                return Error(errorDetalle);

            var ultimoNumero = await _dbContext.Facturas
                .OrderByDescending(f => f.FacturaID)
                .Select(f => f.NumeroFactura)
                .FirstOrDefaultAsync(cancellationToken);

            var numeroFactura = ReglasFacturacion.SiguienteNumero(ultimoNumero);
            var ahora = DateTime.UtcNow;

            var nuevaFactura = new Factura
            {
                OrdenCompletaID = ordenCompletaId,
                ClienteID = orden.ClienteID.Value,
                NumeroFactura = numeroFactura,
                FechaEmision = ahora,
                FechaVencimiento = ReglasFacturacion.CalcularVencimiento(ahora),
                Subtotal = totales.Subtotal,
                Impuestos = totales.Impuestos,
                Total = totales.Total,
                SaldoPendiente = totales.Total,
                Estado = ReglasFacturacion.EstadoPendiente,
                CreadoPorUsuarioID = usuarioId,
                CreadoEn = ahora,
                Detalles = totales.Lineas
                    .Select(linea => new FacturaDetalle
                    {
                        Descripcion = linea.Descripcion,
                        Cantidad = linea.Cantidad,
                        PrecioUnitario = linea.PrecioUnitario,
                        SubtotalLinea = linea.SubtotalLinea
                    })
                    .ToList()
            };

            _dbContext.Facturas.Add(nuevaFactura);

            await _dbContext.SaveChangesAsync(cancellationToken);

            _dbContext.SecurityAudits.Add(new SecurityAudit
            {
                ActorUserId = usuarioId,
                Event = "FacturaGenerada",
                Detail = ReglasBitacoraAuditoria.NormalizarDetalle(
                    string.Create(
                        CultureInfo.InvariantCulture,
                        $"Entidad=Factura;FacturaID={nuevaFactura.FacturaID};Numero={numeroFactura};OrdenID={ordenCompletaId};Total={totales.Total:F2}")),
                AtUtc = ahora
            });

            await _dbContext.SaveChangesAsync(cancellationToken);

            await transaction.CommitAsync(cancellationToken);

            return new GenerarFacturaResponse
            {
                Exitoso = true,
                FacturaID = nuevaFactura.FacturaID,
                NumeroFactura = numeroFactura
            };
        }
        catch (Exception ex) when (ex is not OperationCanceledException)
        {
            await transaction.RollbackAsync(CancellationToken.None);
            LogErrorFactura(_logger, ordenCompletaId, ex);

            return Error(EsquemaBaseDatos.EstaDesactualizada(ex)
                ? EsquemaBaseDatos.MensajeDesactualizada
                : "No se pudo generar la factura. Intente de nuevo en unos segundos.");
        }
    }

    private static GenerarFacturaResponse Error(string mensaje) =>
        new() { Exitoso = false, Mensaje = mensaje };
}

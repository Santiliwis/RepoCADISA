using System.Globalization;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Logging;
using SGO.CADISA.Application.InterfazAD;
using SGO.CADISA.Application.Objetos;

namespace SGO.CADISA.Infrastructure.Persistence.AccesoDatos;

public class RegistrarPagoAD : IRegistrarPagoAD
{
    private static readonly Action<ILogger, int, Exception?> LogErrorPago =
        LoggerMessage.Define<int>(
            LogLevel.Error,
            new EventId(1, nameof(RegistrarPagoAD)),
            "No se pudo registrar el pago de la factura {FacturaId}.");

    private readonly CadisaDbContext _db;
    private readonly ILogger<RegistrarPagoAD> _logger;

    public RegistrarPagoAD(CadisaDbContext db, ILogger<RegistrarPagoAD> logger)
    {
        _db = db;
        _logger = logger;
    }

    public async Task<RegistrarPagoResponse> RegistrarAsync(
        int facturaId,
        RegistrarPagoRequest request,
        int usuarioId,
        CancellationToken cancellationToken)
    {
        await using var transaction =
            await _db.Database.BeginTransactionAsync(cancellationToken);

        try
        {
            // UPDLOCK: si dos personas registran un pago a la misma factura al mismo
            // tiempo, la segunda espera y valida contra el saldo ya actualizado.
            var factura = await _db.Facturas
                .FromSqlInterpolated(
                    $"SELECT * FROM dbo.Facturas WITH (UPDLOCK, ROWLOCK) WHERE FacturaID = {facturaId}")
                .FirstOrDefaultAsync(cancellationToken);

            if (factura == null)
                return Error("La factura no existe.");

            var hoy = ReglasFacturacion.FechaLocal(DateTime.UtcNow);
            var fechaEmision = ReglasFacturacion.FechaLocal(factura.FechaEmision);

            var error = ReglasFacturacion.ValidarPago(
                factura.Estado, factura.SaldoPendiente, request, fechaEmision, hoy);

            if (error is not null)
                return Error(error);

            // Un pago de un día anterior queda al inicio de ese día en Costa Rica.
            var fechaPago = request.Fecha is { } fecha && fecha != hoy
                ? ReglasFacturacion.InicioDelDiaUtc(fecha)
                : DateTime.UtcNow;

            var pago = new Pago
            {
                FacturaID = facturaId,
                Monto = request.Monto,
                MedioPago = request.MedioPago.Trim(),
                Referencia = request.Referencia.Trim(),
                UsuarioID = usuarioId,
                Fecha = fechaPago
            };

            _db.Pagos.Add(pago);

            factura.SaldoPendiente -= request.Monto;
            factura.Estado = ReglasFacturacion.EstadoTrasPago(factura.SaldoPendiente);

            await _db.SaveChangesAsync(cancellationToken);

            _db.SecurityAudits.Add(new SecurityAudit
            {
                ActorUserId = usuarioId,
                Event = "PagoRegistrado",
                Detail = ReglasBitacoraAuditoria.NormalizarDetalle(
                    string.Create(
                        CultureInfo.InvariantCulture,
                        $"Entidad=Pago;PagoID={pago.PagoID};FacturaID={facturaId};Numero={factura.NumeroFactura};Monto={request.Monto:F2};Saldo={factura.SaldoPendiente:F2};Estado={factura.Estado}")),
                AtUtc = DateTime.UtcNow
            });

            await _db.SaveChangesAsync(cancellationToken);
            await transaction.CommitAsync(cancellationToken);

            return new RegistrarPagoResponse
            {
                Exitoso = true,
                Mensaje = "Pago registrado exitosamente.",
                SaldoRestante = factura.SaldoPendiente,
                EstadoFactura = factura.Estado
            };
        }
        catch (Exception ex) when (ex is not OperationCanceledException)
        {
            await transaction.RollbackAsync(CancellationToken.None);
            LogErrorPago(_logger, facturaId, ex);

            return Error(EsquemaBaseDatos.EstaDesactualizada(ex)
                ? EsquemaBaseDatos.MensajeDesactualizada
                : "No se pudo registrar el pago. El saldo no cambió; intente de nuevo.");
        }
    }

    private static RegistrarPagoResponse Error(string mensaje) =>
        new() { Exitoso = false, Mensaje = mensaje };
}

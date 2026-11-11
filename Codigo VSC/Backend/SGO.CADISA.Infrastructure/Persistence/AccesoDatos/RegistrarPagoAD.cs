
using Microsoft.EntityFrameworkCore;
using SGO.CADISA.Application.InterfazAD;
using SGO.CADISA.Application.Objetos;

namespace SGO.CADISA.Infrastructure.Persistence.AccesoDatos;

public class RegistrarPagoAD : IRegistrarPagoAD
{
    private readonly CadisaDbContext _db;

    public RegistrarPagoAD(CadisaDbContext db)
    {
        _db = db;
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
            var factura = await _db.Facturas
                .FirstOrDefaultAsync(
                    f => f.FacturaID == facturaId,
                    cancellationToken);

            if (factura == null)
                return new RegistrarPagoResponse
                {
                    Exitoso = false,
                    Mensaje = "La factura no existe."
                };

            if (factura.Estado == "Pagada" ||
                factura.SaldoPendiente <= 0)
                return new RegistrarPagoResponse
                {
                    Exitoso = false,
                    Mensaje = "Esta factura ya está pagada en su totalidad."
                };

            if (request.Monto <= 0)
                return new RegistrarPagoResponse
                {
                    Exitoso = false,
                    Mensaje = "El monto debe ser mayor a cero."
                };

            if (request.Monto > factura.SaldoPendiente)
                return new RegistrarPagoResponse
                {
                    Exitoso = false,
                    Mensaje = $"El monto excede el saldo pendiente (₡{factura.SaldoPendiente})."
                };

            var nuevoPago = new Pago
            {
                FacturaID = facturaId,
                Monto = request.Monto,
                MedioPago = request.MedioPago,
                Referencia = request.Referencia,
                UsuarioID = usuarioId,
                Fecha = DateTime.UtcNow
            };

            _db.Pagos.Add(nuevoPago);

            factura.SaldoPendiente -= request.Monto;

            factura.Estado = factura.SaldoPendiente == 0
                ? "Pagada"
                : "Abonada";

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
        catch (Exception)
        {
            await transaction.RollbackAsync(cancellationToken);

            return new RegistrarPagoResponse
            {
                Exitoso = false,
                Mensaje = "Error interno al registrar el pago."
            };
        }
    }
}

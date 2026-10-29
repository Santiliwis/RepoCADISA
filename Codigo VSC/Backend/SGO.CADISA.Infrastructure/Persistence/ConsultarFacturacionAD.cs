using Microsoft.EntityFrameworkCore;
using SGO.CADISA.Application.InterfazAD;
using SGO.CADISA.Application.Objetos;

namespace SGO.CADISA.Infrastructure.Persistence.AccesoDatos;

public class ConsultarFacturacionAD : IConsultarFacturacionAD
{
    private readonly CadisaDbContext _db;

    public ConsultarFacturacionAD(CadisaDbContext db)
    {
        _db = db;
    }

    public async Task<List<FacturaResumenDto>> ObtenerPorEstadoAsync(string? estado, CancellationToken cancellationToken)
    {
        var query = from f in _db.Facturas.AsNoTracking()
                    join c in _db.Clientes.AsNoTracking() on f.ClienteID equals c.ClienteID
                    select new { f, c };

        if (!string.IsNullOrWhiteSpace(estado))
        {
            query = query.Where(x => x.f.Estado == estado);
        }

        var resultado = await query.Select(x => new FacturaResumenDto
        {
            FacturaID = x.f.FacturaID,
            NumeroFactura = x.f.NumeroFactura,
            ClienteID = x.f.ClienteID,
            // NOTA: Si tu entidad Cliente tiene una propiedad "Nombre" o "NombreCompleto", cámbialo aquí abajo.
            ClienteNombre = "Cliente " + x.f.ClienteID,
            FechaEmision = x.f.FechaEmision,
            FechaVencimiento = x.f.FechaVencimiento,
            Total = x.f.Total,
            SaldoPendiente = x.f.SaldoPendiente,
            Abonado = x.f.Total - x.f.SaldoPendiente,
            Estado = x.f.Estado
        }).ToListAsync(cancellationToken);

        return resultado;
    }

    public async Task<EstadoCuentaResponse?> ObtenerEstadoCuentaAsync(int clienteId, CancellationToken cancellationToken)
    {
        var clienteExiste = await _db.Clientes.AnyAsync(c => c.ClienteID == clienteId, cancellationToken);
        if (!clienteExiste) return null;

        var facturas = await _db.Facturas.AsNoTracking()
            .Where(f => f.ClienteID == clienteId)
            .Select(f => new { f.FacturaID, f.NumeroFactura, f.FechaEmision, f.Total })
            .ToListAsync(cancellationToken);

        var facturaIds = facturas.Select(f => f.FacturaID).ToList();

        var pagos = await _db.Pagos.AsNoTracking()
            .Where(p => facturaIds.Contains(p.FacturaID))
            .Select(p => new { p.PagoID, p.FacturaID, p.Fecha, p.Monto, p.MedioPago })
            .ToListAsync(cancellationToken);

        var movimientos = new List<MovimientoEstadoCuentaDto>();

        // Cargos (Facturas)
        foreach (var f in facturas)
        {
            movimientos.Add(new MovimientoEstadoCuentaDto
            {
                Fecha = f.FechaEmision,
                Documento = f.NumeroFactura,
                Tipo = "Factura",
                Cargo = f.Total,
                Abono = 0
            });
        }

        // Abonos (Pagos)
        foreach (var p in pagos)
        {
            var facturaAsociada = facturas.FirstOrDefault(f => f.FacturaID == p.FacturaID);
            movimientos.Add(new MovimientoEstadoCuentaDto
            {
                Fecha = p.Fecha,
                Documento = $"Recibo {p.PagoID} ({p.MedioPago}) - Fact {facturaAsociada?.NumeroFactura}",
                Tipo = "Pago",
                Cargo = 0,
                Abono = p.Monto
            });
        }

        // Ordenar y calcular saldo
        movimientos = movimientos.OrderBy(m => m.Fecha).ThenBy(m => m.Tipo).ToList();

        decimal saldoAcumulado = 0;
        foreach (var mov in movimientos)
        {
            saldoAcumulado += mov.Cargo - mov.Abono;
            mov.SaldoAcumulado = saldoAcumulado;
        }

        return new EstadoCuentaResponse
        {
            ClienteID = clienteId,
            ClienteNombre = "Cliente " + clienteId,
            SaldoTotal = saldoAcumulado,
            Movimientos = movimientos
        };
    }
}

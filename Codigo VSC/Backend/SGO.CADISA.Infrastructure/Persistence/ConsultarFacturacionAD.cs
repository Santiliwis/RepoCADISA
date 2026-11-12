using Microsoft.EntityFrameworkCore;
using SGO.CADISA.Application.InterfazAD;
using SGO.CADISA.Application.Objetos;

namespace SGO.CADISA.Infrastructure.Persistence.AccesoDatos;

public class ConsultarFacturacionAD : IConsultarFacturacionAD
{
    private const int MaximoOrdenesPorFacturar = 200;

    private readonly CadisaDbContext _db;

    public ConsultarFacturacionAD(CadisaDbContext db)
    {
        _db = db;
    }

    public async Task<List<FacturaResumenDto>> ObtenerPorEstadoAsync(string? estado, CancellationToken cancellationToken)
    {
        var query = _db.Facturas.AsNoTracking();

        if (!string.IsNullOrWhiteSpace(estado))
        {
            query = query.Where(f => f.Estado == estado);
        }

        var resultado = await query
            .OrderByDescending(f => f.FechaEmision)
            .Select(f => new FacturaResumenDto
            {
                FacturaID = f.FacturaID,
                NumeroFactura = f.NumeroFactura,
                ClienteID = f.ClienteID,
                FechaEmision = f.FechaEmision,
                FechaVencimiento = f.FechaVencimiento,
                Total = f.Total,
                SaldoPendiente = f.SaldoPendiente,
                Abonado = f.Total - f.SaldoPendiente,
                Estado = f.Estado
            })
            .ToListAsync(cancellationToken);

        var nombres = await ObtenerNombresClientesAsync(
            resultado.Select(f => f.ClienteID), cancellationToken);

        foreach (var factura in resultado)
        {
            factura.ClienteNombre = NombreOGenerico(nombres, factura.ClienteID);
        }

        return resultado;
    }

    public async Task<EstadoCuentaResponse?> ObtenerEstadoCuentaAsync(int clienteId, CancellationToken cancellationToken)
    {
        var nombres = await ObtenerNombresClientesAsync([clienteId], cancellationToken);
        if (!nombres.ContainsKey(clienteId)) return null;

        var facturas = await _db.Facturas.AsNoTracking()
            .Where(f => f.ClienteID == clienteId && f.Estado != ReglasFacturacion.EstadoAnulada)
            .Select(f => new { f.FacturaID, f.NumeroFactura, f.FechaEmision, f.Total })
            .ToListAsync(cancellationToken);

        var facturaIds = facturas.Select(f => f.FacturaID).ToList();

        var pagos = await _db.Pagos.AsNoTracking()
            .Where(p => facturaIds.Contains(p.FacturaID))
            .Select(p => new { p.PagoID, p.FacturaID, p.Fecha, p.Monto, p.MedioPago })
            .ToListAsync(cancellationToken);

        var movimientos = new List<MovimientoEstadoCuentaDto>();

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

        foreach (var p in pagos)
        {
            var facturaAsociada = facturas.First(f => f.FacturaID == p.FacturaID);
            movimientos.Add(new MovimientoEstadoCuentaDto
            {
                Fecha = p.Fecha,
                Documento = $"Recibo {p.PagoID} ({p.MedioPago}) · {facturaAsociada.NumeroFactura}",
                Tipo = "Pago",
                Cargo = 0,
                Abono = p.Monto
            });
        }

        // Orden cronológico por día de Costa Rica; el mismo día, la factura antes que sus pagos.
        movimientos = movimientos
            .OrderBy(m => ReglasFacturacion.FechaLocal(m.Fecha))
            .ThenBy(m => m.Tipo == "Factura" ? 0 : 1)
            .ThenBy(m => m.Fecha)
            .ToList();

        decimal saldoAcumulado = 0;
        foreach (var mov in movimientos)
        {
            saldoAcumulado += mov.Cargo - mov.Abono;
            mov.SaldoAcumulado = saldoAcumulado;
        }

        return new EstadoCuentaResponse
        {
            ClienteID = clienteId,
            ClienteNombre = NombreOGenerico(nombres, clienteId),
            SaldoTotal = saldoAcumulado,
            Movimientos = movimientos
        };
    }

    public async Task<FacturaDetalleDto?> ObtenerFacturaAsync(int facturaId, CancellationToken cancellationToken)
    {
        var factura = await _db.Facturas
            .Include(f => f.Detalles)
            .AsNoTracking()
            .FirstOrDefaultAsync(f => f.FacturaID == facturaId, cancellationToken);

        if (factura is null) return null;

        var nombres = await ObtenerNombresClientesAsync([factura.ClienteID], cancellationToken);

        var numeroOrden = await _db.OrdenesCompletas.AsNoTracking()
            .Where(o => o.OrdenCompletaID == factura.OrdenCompletaID)
            .Select(o => o.NumeroOrden)
            .FirstOrDefaultAsync(cancellationToken);

        var identificacion = await _db.Clientes.AsNoTracking()
            .Where(c => c.ClienteID == factura.ClienteID)
            .Select(c => c.Cedula)
            .FirstOrDefaultAsync(cancellationToken);

        var pagos = await _db.Pagos.AsNoTracking()
            .Where(p => p.FacturaID == factura.FacturaID)
            .OrderBy(p => p.Fecha)
            .Select(p => new PagoFacturaDto
            {
                Fecha = p.Fecha,
                MedioPago = p.MedioPago,
                Referencia = p.Referencia,
                Monto = p.Monto
            })
            .ToListAsync(cancellationToken);

        return new FacturaDetalleDto
        {
            FacturaID = factura.FacturaID,
            NumeroFactura = factura.NumeroFactura,
            OrdenCompletaID = factura.OrdenCompletaID,
            NumeroOrden = numeroOrden ?? string.Empty,
            ClienteID = factura.ClienteID,
            ClienteNombre = NombreOGenerico(nombres, factura.ClienteID),
            ClienteIdentificacion = identificacion ?? string.Empty,
            Pagos = pagos,
            FechaEmision = factura.FechaEmision,
            FechaVencimiento = factura.FechaVencimiento,
            Estado = factura.Estado,
            Subtotal = factura.Subtotal,
            Impuestos = factura.Impuestos,
            Total = factura.Total,
            SaldoPendiente = factura.SaldoPendiente,
            Detalles = factura.Detalles
                .OrderBy(d => d.FacturaDetalleID)
                .Select(d => new FacturaDetalleLineaDto
                {
                    Descripcion = d.Descripcion,
                    Cantidad = d.Cantidad,
                    PrecioUnitario = d.PrecioUnitario,
                    SubtotalLinea = d.SubtotalLinea
                })
                .ToList()
        };
    }

    // Órdenes finalizadas, con cliente y sin factura activa (RM-07-01).
    public async Task<List<OrdenPorFacturarDto>> ObtenerOrdenesPorFacturarAsync(CancellationToken cancellationToken)
    {
        var ordenes = await (
            from orden in _db.OrdenesCompletas.AsNoTracking()
            join estado in _db.Estados.AsNoTracking()
                on orden.EstadoID equals (int?)estado.EstadoID
            join categoria in _db.StateCategories.AsNoTracking()
                on estado.CategoriaEstadoID equals categoria.Id
            where categoria.Name == "Ordenes"
                  && EstadosOrden.Facturables.Contains(estado.NombreEstado)
                  && orden.ClienteID != null
                  && !_db.Facturas.Any(f =>
                      f.OrdenCompletaID == orden.OrdenCompletaID
                      && f.Estado != ReglasFacturacion.EstadoAnulada)
            orderby orden.Fecha descending, orden.OrdenCompletaID descending
            select new OrdenPorFacturarDto
            {
                OrdenCompletaID = orden.OrdenCompletaID,
                NumeroOrden = orden.NumeroOrden ?? string.Empty,
                ClienteID = orden.ClienteID!.Value,
                FechaServicio = orden.Fecha,
                MontoEstimado = orden.MontoEstimado,
                Estado = estado.NombreEstado
            })
            .Take(MaximoOrdenesPorFacturar)
            .ToListAsync(cancellationToken);

        var nombres = await ObtenerNombresClientesAsync(
            ordenes.Select(o => o.ClienteID), cancellationToken);

        foreach (var orden in ordenes)
        {
            orden.ClienteNombre = NombreOGenerico(nombres, orden.ClienteID);
        }

        return ordenes;
    }

    // DEF-03: nombre de la persona o razón social de la empresa, igual que en Órdenes.
    private async Task<Dictionary<int, string>> ObtenerNombresClientesAsync(
        IEnumerable<int> clienteIds,
        CancellationToken cancellationToken)
    {
        var ids = clienteIds.Distinct().ToArray();
        if (ids.Length == 0) return [];

        var clientes = await _db.Clientes.AsNoTracking()
            .Where(cliente => ids.Contains(cliente.ClienteID))
            .Select(cliente => new
            {
                cliente.ClienteID,
                Nombre = cliente.TipoClienteID == 1
                    ? _db.Personas
                        .Where(persona => persona.Cedula == cliente.Cedula)
                        .Select(persona => persona.Nombre + " "
                            + persona.Apellido1 + " " + (persona.Apellido2 ?? ""))
                        .FirstOrDefault()
                    : _db.Empresas
                        .Where(empresa => empresa.EmpresaID == cliente.EmpresaID)
                        .Select(empresa => empresa.RazonSocial)
                        .FirstOrDefault()
            })
            .ToListAsync(cancellationToken);

        return clientes.ToDictionary(
            cliente => cliente.ClienteID,
            cliente => string.Join(' ', (cliente.Nombre ?? string.Empty)
                .Split(' ', StringSplitOptions.RemoveEmptyEntries)));
    }

    private static string NombreOGenerico(Dictionary<int, string> nombres, int clienteId) =>
        nombres.TryGetValue(clienteId, out var nombre) && nombre.Length > 0
            ? nombre
            : $"Cliente {clienteId}";
}

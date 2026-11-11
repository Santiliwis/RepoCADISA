
using Microsoft.EntityFrameworkCore;
using SGO.CADISA.Application.InterfazAD;
using SGO.CADISA.Application.Objetos;
using SGO.CADISA.Infrastructure.Persistence;

namespace SGO.CADISA.Infrastructure.Persistence.AccesoDatos;

public class GenerarFacturaAD : IGenerarFacturaAD
{
    private readonly CadisaDbContext _dbContext;

    public GenerarFacturaAD(CadisaDbContext dbContext)
    {
        _dbContext = dbContext;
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
            var orden = await _dbContext.OrdenesCompletas
                .FirstOrDefaultAsync(
                    o => o.OrdenCompletaID == ordenCompletaId,
                    cancellationToken);

            if (orden == null)
                return new GenerarFacturaResponse
                {
                    Exitoso = false,
                    Mensaje = "La orden no existe."
                };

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
                return new GenerarFacturaResponse
                {
                    Exitoso = false,
                    Mensaje = "La orden debe estar Finalizada para facturar."
                };

            if (orden.ClienteID == null || orden.ClienteID <= 0)
                return new GenerarFacturaResponse
                {
                    Exitoso = false,
                    Mensaje = "La orden no tiene cliente asociado."
                };

            var facturaActiva = await _dbContext.Facturas
                .FirstOrDefaultAsync(
                    f => f.OrdenCompletaID == ordenCompletaId
                         && f.Estado != "Anulada",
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

            // Obtener las líneas de la orden desde la base de datos.
            var lineasDb = await (
                from relacion in _dbContext.OrdenesMedias
                join detalle in _dbContext.OrdenesUnitarias
                    on relacion.OrdenUnitariaID equals detalle.OrdenUnitariaID
                join servicio in _dbContext.Servicios
                    on detalle.ServicioID equals servicio.ServicioID
                where relacion.OrdenCompletaID == ordenCompletaId
                select new
                {
                    Descripcion = servicio.Nombre,
                    Cantidad = detalle.Cantidad ?? 0,
                    PrecioUnitario = detalle.PrecioUnitarioAplicado ?? 0,
                    Impuesto = detalle.ImpuestoAplicado ?? 0
                }
            ).ToListAsync(cancellationToken);

            decimal subtotal = 0;
            decimal impuestos = 0;

            var facturaDetalles = new List<FacturaDetalle>();

            foreach (var linea in lineasDb)
            {
                decimal subLinea = Math.Round(
                    linea.Cantidad * linea.PrecioUnitario, 2);

                decimal impLinea = Math.Round(
                    subLinea * (linea.Impuesto / 100m), 2);

                subtotal += subLinea;
                impuestos += impLinea;

                facturaDetalles.Add(new FacturaDetalle
                {
                    Descripcion = linea.Descripcion,
                    Cantidad = linea.Cantidad,
                    PrecioUnitario = linea.PrecioUnitario,
                    SubtotalLinea = subLinea
                });
            }

            decimal total = subtotal + impuestos;

            var ultimoNumero = await _dbContext.Facturas
                .OrderByDescending(f => f.FacturaID)
                .Select(f => f.NumeroFactura)
                .FirstOrDefaultAsync(cancellationToken);

            int sig = 1;

            if (!string.IsNullOrEmpty(ultimoNumero) &&
                int.TryParse(
                    ultimoNumero.Replace("F-", ""),
                    out int num))
            {
                sig = num + 1;
            }

            string numeroFactura = $"F-{sig:D8}";

            var nuevaFactura = new Factura
            {
                OrdenCompletaID = ordenCompletaId,
                ClienteID = orden.ClienteID.Value,
                NumeroFactura = numeroFactura,
                FechaEmision = DateTime.UtcNow,
                Subtotal = subtotal,
                Impuestos = impuestos,
                Total = total,
                SaldoPendiente = total,
                Estado = "Pendiente",
                CreadoPorUsuarioID = usuarioId,
                CreadoEn = DateTime.UtcNow,
                Detalles = facturaDetalles
            };

            _dbContext.Facturas.Add(nuevaFactura);

            await _dbContext.SaveChangesAsync(cancellationToken);

            await transaction.CommitAsync(cancellationToken);

            return new GenerarFacturaResponse
            {
                Exitoso = true,
                FacturaID = nuevaFactura.FacturaID,
                NumeroFactura = numeroFactura
            };
        }
        catch (Exception ex)
        {
            await transaction.RollbackAsync(cancellationToken);

            return new GenerarFacturaResponse
            {
                Exitoso = false,
                Mensaje = $"Error interno: {ex.Message}"
            };
        }
    }
}

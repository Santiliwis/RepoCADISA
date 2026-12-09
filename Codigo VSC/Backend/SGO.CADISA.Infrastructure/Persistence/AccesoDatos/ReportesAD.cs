using Microsoft.EntityFrameworkCore;
using SGO.CADISA.Application.InterfazAD;
using SGO.CADISA.Application.Objetos;
using SGO.CADISA.Infrastructure.Persistence;

namespace SGO.CADISA.Infrastructure.Persistence.AccesoDatos;

public sealed class ReportesAD(CadisaDbContext db) : IReportesAD
{
    public const string OpOrdenes = "op.ordenes";
    public const string OpCompletadas = "op.ordenesCompletadas";
    public const string OpPendientes = "op.ordenesPendientes";
    public const string FinFacturado = "fin.totalFacturado";
    public const string FinCobrado = "fin.totalCobrado";
    public const string FinPendiente = "fin.saldoPendiente";

    // CORREGIDO: Parámetro cambiado de 'f' a 'filtro'
    public async Task<ReporteResponse> GenerarAsync(ReporteFiltro filtro, CancellationToken ct) =>
        filtro.Tipo == TipoReporte.Operativo
            ? await GenerarOperativoAsync(filtro, ct)
            : await GenerarFinancieroAsync(filtro, ct);

    private async Task<ReporteResponse> GenerarOperativoAsync(ReporteFiltro f, CancellationToken ct)
    {
        var desde = f.FechaInicio.ToDateTime(TimeOnly.MinValue);
        var hasta = f.FechaFin.ToDateTime(TimeOnly.MinValue).AddDays(1);

        var baseQuery = db.OrdenesCompletas.AsNoTracking()
            .Where(o => o.Fecha != null && o.Fecha >= desde && o.Fecha < hasta);

        var total = await baseQuery.CountAsync(ct);
        if (total == 0) return SinDatos(f);

        var porEstado = await (
            from o in baseQuery
            join e in db.Estados.AsNoTracking() on o.EstadoID equals (int?)e.EstadoID into eg
            from e in eg.DefaultIfEmpty()
            group o by (e == null ? "(sin estado)" : e.NombreEstado) into g
            select new { Estado = g.Key, Cantidad = g.Count() }
        ).ToListAsync(ct);

        // Una orden completada es la que terminó el trabajo: los mismos estados que se facturan.
        var completadas = porEstado.Where(x => EstadosOrden.EsFacturable(x.Estado)).Sum(x => x.Cantidad);
        // Una orden pendiente es toda orden abierta que aún no concluye ni se canceló.
        var pendientes = porEstado.Where(x => EstadosOrden.EsPendiente(x.Estado)).Sum(x => x.Cantidad);

        var indicadores = new List<IndicadorReporte>
        {
            new() { Codigo = OpOrdenes,     Nombre = "Órdenes en el período", Valor = total,       CantidadRegistros = total,       TieneDesglose = true },
            new() { Codigo = OpCompletadas, Nombre = "Órdenes completadas",    Valor = completadas, CantidadRegistros = completadas, TieneDesglose = completadas > 0 },
            new() { Codigo = OpPendientes,  Nombre = "Órdenes pendientes",     Valor = pendientes,  CantidadRegistros = pendientes,  TieneDesglose = pendientes > 0 },
        };

        return new ReporteResponse
        {
            Tipo = f.Tipo,
            FechaInicio = f.FechaInicio,
            FechaFin = f.FechaFin,
            GeneradoUtc = DateTime.UtcNow,
            SinDatos = false,
            Indicadores = indicadores
        };
    }

    private async Task<ReporteResponse> GenerarFinancieroAsync(ReporteFiltro f, CancellationToken ct)
    {
        var desde = f.FechaInicio.ToDateTime(TimeOnly.MinValue);
        var hasta = f.FechaFin.ToDateTime(TimeOnly.MinValue).AddDays(1);

        var facturasQ = db.Facturas.AsNoTracking()
            .Where(x => x.FechaEmision >= desde && x.FechaEmision < hasta
                     && x.Estado != "Anulada");
        var pagosQ = db.Pagos.AsNoTracking()
            .Where(p => p.Fecha >= desde && p.Fecha < hasta);

        var cantFact = await facturasQ.CountAsync(ct);
        var cantPagos = await pagosQ.CountAsync(ct);
        if (cantFact == 0 && cantPagos == 0) return SinDatos(f);

        var facturado = await facturasQ.SumAsync(x => (decimal?)x.Total, ct) ?? 0m;
        var cobrado = await pagosQ.SumAsync(p => (decimal?)p.Monto, ct) ?? 0m;
        var saldo = await facturasQ.SumAsync(x => (decimal?)x.SaldoPendiente, ct) ?? 0m;

        var indicadores = new List<IndicadorReporte>
        {
            new() { Codigo = FinFacturado, Nombre = "Total facturado", Valor = facturado, CantidadRegistros = cantFact,  TieneDesglose = cantFact > 0 },
            new() { Codigo = FinCobrado,   Nombre = "Total cobrado",   Valor = cobrado,   CantidadRegistros = cantPagos, TieneDesglose = cantPagos > 0 },
            new() { Codigo = FinPendiente, Nombre = "Saldo pendiente", Valor = saldo,     CantidadRegistros = cantFact,  TieneDesglose = saldo > 0 },
        };

        return new ReporteResponse
        {
            Tipo = f.Tipo,
            FechaInicio = f.FechaInicio,
            FechaFin = f.FechaFin,
            GeneradoUtc = DateTime.UtcNow,
            SinDatos = false,
            Indicadores = indicadores
        };
    }

    private static ReporteResponse SinDatos(ReporteFiltro f) => new()
    {
        Tipo = f.Tipo,
        FechaInicio = f.FechaInicio,
        FechaFin = f.FechaFin,
        GeneradoUtc = DateTime.UtcNow,
        SinDatos = true,
        Indicadores = []
    };

    // CORREGIDO: Parámetro cambiado de 'codigo' a 'codigoIndicador'
    public async Task<DesgloseResponse?> ObtenerDesgloseAsync(
        string codigoIndicador, DateOnly desde, DateOnly hasta, TipoReporte tipo, CancellationToken ct)
    {
        var d = desde.ToDateTime(TimeOnly.MinValue);
        var h = hasta.ToDateTime(TimeOnly.MinValue).AddDays(1);

        return codigoIndicador switch
        {
            FinFacturado => await DesgloseFacturasAsync(d, h, soloConSaldo: false, ct),
            FinPendiente => await DesgloseFacturasAsync(d, h, soloConSaldo: true, ct),
            FinCobrado => await DesglosePagosAsync(d, h, ct),
            OpOrdenes => await DesgloseOrdenesAsync(d, h, OpOrdenes, null, ct),
            OpCompletadas => await DesgloseOrdenesAsync(d, h, OpCompletadas, EstadosOrden.Facturables, ct),
            OpPendientes => await DesgloseOrdenesAsync(d, h, OpPendientes, EstadosOrden.Pendientes, ct),
            _ => null
        };
    }

    private async Task<DesgloseResponse> DesgloseOrdenesAsync(
        DateTime desde, DateTime hasta, string codigo, string[]? estados, CancellationToken ct)
    {
        var q = from o in db.OrdenesCompletas.AsNoTracking()
                where o.Fecha != null && o.Fecha >= desde && o.Fecha < hasta
                join e in db.Estados.AsNoTracking() on o.EstadoID equals (int?)e.EstadoID into eg
                from e in eg.DefaultIfEmpty()
                where estados == null || (e != null && estados.Contains(e.NombreEstado))
                join c in db.Clientes.AsNoTracking() on o.ClienteID equals (int?)c.ClienteID into cg
                from c in cg.DefaultIfEmpty()
                join p in db.Personas.AsNoTracking() on c.Cedula equals p.Cedula into pg
                from p in pg.DefaultIfEmpty()
                join emp in db.Empresas.AsNoTracking() on c.EmpresaID equals (int?)emp.EmpresaID into empg
                from emp in empg.DefaultIfEmpty()
                orderby o.Fecha
                select new OrdenDesgloseItem(
                    o.OrdenCompletaID, o.NumeroOrden, o.Fecha!.Value,
                    o.ClienteID,
                    emp != null
                        ? emp.RazonSocial
                        : p == null ? null : (p.Nombre + " " + p.Apellido1 + " " + p.Apellido2),
                    o.MontoEstimado ?? 0m);

        var items = await q.ToListAsync(ct);
        return new DesgloseResponse
        {
            IndicadorCodigo = codigo,
            Total = items.Sum(i => i.Monto),
            Registros = items.Cast<object>().ToList()
        };
    }

    private async Task<DesgloseResponse> DesgloseFacturasAsync(
        DateTime desde, DateTime hasta, bool soloConSaldo, CancellationToken ct)
    {
        var q = db.Facturas.AsNoTracking()
            .Where(x => x.FechaEmision >= desde && x.FechaEmision < hasta
                     && x.Estado != "Anulada");
        if (soloConSaldo) q = q.Where(x => x.SaldoPendiente > 0);

        var rows = await (
            from f in q
            join c in db.Clientes.AsNoTracking() on f.ClienteID equals c.ClienteID into cg
            from c in cg.DefaultIfEmpty()
            join p in db.Personas.AsNoTracking() on c.Cedula equals p.Cedula into pg
            from p in pg.DefaultIfEmpty()
            join emp in db.Empresas.AsNoTracking() on c.EmpresaID equals (int?)emp.EmpresaID into empg
            from emp in empg.DefaultIfEmpty()
            orderby f.FechaEmision
            select new
            {
                f.FacturaID,
                f.NumeroFactura,
                f.FechaEmision,
                f.ClienteID,
                f.Estado,
                f.Total,
                f.SaldoPendiente,
                Nombre = emp != null
                    ? emp.RazonSocial
                    : p == null ? null : (p.Nombre + " " + p.Apellido1 + " " + p.Apellido2)
            }
        ).ToListAsync(ct);

        var items = rows.Select(r => new FacturaDesgloseItem(
            r.FacturaID, r.NumeroFactura, r.FechaEmision,
            r.ClienteID, r.Nombre, r.Estado, r.Total, r.SaldoPendiente)).ToList();

        return new DesgloseResponse
        {
            IndicadorCodigo = soloConSaldo ? FinPendiente : FinFacturado,
            Total = items.Sum(i => i.Total),
            Registros = items.Cast<object>().ToList()
        };
    }

    private async Task<DesgloseResponse> DesglosePagosAsync(
        DateTime desde, DateTime hasta, CancellationToken ct)
    {
        var items = await (
            from p in db.Pagos.AsNoTracking()
            where p.Fecha >= desde && p.Fecha < hasta
            join f in db.Facturas.AsNoTracking() on p.FacturaID equals f.FacturaID
            orderby p.Fecha
            select new PagoDesgloseItem(
                p.PagoID, p.FacturaID, f.NumeroFactura,
                p.Fecha, p.MedioPago, p.Referencia, p.Monto)
        ).ToListAsync(ct);

        return new DesgloseResponse
        {
            IndicadorCodigo = FinCobrado,
            Total = items.Sum(i => i.Monto),
            Registros = items.Cast<object>().ToList()
        };
    }

    public async Task RegistrarExportacionAsync(
        int? actorUsuarioId,
        TipoReporte tipo,
        string formato,
        DateOnly desde,
        DateOnly hasta,
        CancellationToken ct)
    {
        db.SecurityAudits.Add(new SecurityAudit
        {
            ActorUserId = actorUsuarioId,
            Event = "ReporteExportado",
            Detail = ReglasBitacoraAuditoria.NormalizarDetalle(
                $"Tipo={tipo};Formato={formato.ToUpperInvariant()};Desde={desde:yyyy-MM-dd};Hasta={hasta:yyyy-MM-dd}"),
        });
        await db.SaveChangesAsync(ct);
    }
}

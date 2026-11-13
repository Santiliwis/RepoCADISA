using SGO.CADISA.Application.Objetos;

namespace SGO.CADISA.Application.InterfazAD;

// RQNF-013: consulta de la bitácora de auditoría de acciones críticas.
public interface IBitacoraAuditoriaAD
{
    Task<BitacoraAuditoriaResponse> ConsultarAsync(
        FiltroBitacoraAuditoria filtro,
        CancellationToken cancellationToken = default);
}

using SGO.CADISA.Application.Objetos;

namespace SGO.CADISA.Application.InterfazAD;

// RM-10-01: prevalidación e importación transaccional de clientes desde Excel.
public interface IImportacionClientesAD
{
    Task<ResultadoImportacionClientes> ValidarAsync(
        string nombreArchivo,
        byte[] contenido,
        CancellationToken cancellationToken);

    Task<ResultadoImportacionClientes> ImportarAsync(
        string nombreArchivo,
        byte[] contenido,
        int actorUsuarioId,
        string nombreUsuario,
        CancellationToken cancellationToken);
}

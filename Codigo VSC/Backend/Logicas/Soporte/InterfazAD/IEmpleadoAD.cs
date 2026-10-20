using SGO.CADISA.Application.Objetos;

namespace SGO.CADISA.Application.InterfazAD;

public interface IEmpleadoAD
{
    Task<int> AgregarEmpleadoAsync(
        Empleado empleado,
        CancellationToken cancellationToken = default);

    Task<bool> ObtenerEmpleadoPorIDAsync(
        int empleadoId,
        CancellationToken cancellationToken = default);

    Task<bool> EditarEmpleadoAsync(
        Empleado empleado,
        CancellationToken cancellationToken = default);

    Task<List<EmpleadoDto>> ObtenerEmpleadosAsync(
        CancellationToken cancellationToken = default);
}

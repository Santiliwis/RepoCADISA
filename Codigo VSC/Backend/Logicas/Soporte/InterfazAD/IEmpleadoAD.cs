namespace SGO.CADISA.Application.Personas;

public interface IEmpleadoAD
{
    Task<int> AgregarEmpleadoAsync(
        Empleado empleado,
        CancellationToken cancellationToken = default);
}
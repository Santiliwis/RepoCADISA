using SGO.CADISA.Application.InterfazAD;
using SGO.CADISA.Application.Objetos;
using SGO.CADISA.Infrastructure.Persistence;

namespace SGO.CADISA.Infrastructure.Persistence.AccesoDatos;

public sealed class EmpleadoAD(CadisaDbContext dbContext) : IEmpleadoAD
{
    public async Task<int> AgregarEmpleadoAsync(
        Empleado empleado,
        CancellationToken cancellationToken = default)
    {
        dbContext.Empleados.Add(empleado);

        await dbContext.SaveChangesAsync(cancellationToken);

        return empleado.EmpleadoId;
    }
}
using Microsoft.EntityFrameworkCore;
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

    public async Task<bool> ObtenerEmpleadoPorIDAsync(
        int EmpleadoId,
        CancellationToken cancellationToken = default)
    {
        var ExisteEmpleado = await dbContext.Empleados
            .FirstOrDefaultAsync(e => e.EmpleadoId == EmpleadoId, cancellationToken);
        if (ExisteEmpleado != null)
        {
            return true;
        }
        else
        {
            return false;
        }
    }

    public async Task<bool> EditarEmpleadoAsync(
        Empleado empleado,
        CancellationToken cancellationToken = default)
    {
        var ExisteEmpleado = await dbContext.Empleados
            .FirstOrDefaultAsync(e => e.EmpleadoId == empleado.EmpleadoId, cancellationToken);
        if (ExisteEmpleado != null)
        {
            ExisteEmpleado.Cedula = empleado.Cedula;
            ExisteEmpleado.EmpleadoId = empleado.EmpleadoId;
            ExisteEmpleado.EstadoId = empleado.EstadoId;
            ExisteEmpleado.Salario = empleado.Salario;
            await dbContext.SaveChangesAsync(cancellationToken);

            return true;
        }
        else
        {
            return false;
        }
    }
}
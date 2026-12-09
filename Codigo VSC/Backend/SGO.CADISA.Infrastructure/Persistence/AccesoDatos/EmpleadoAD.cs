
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
        int empleadoId,
        CancellationToken cancellationToken = default)
    {
        return await dbContext.Empleados
            .AnyAsync(
                e => e.EmpleadoId == empleadoId,
                cancellationToken);
    }

    public async Task<bool> EditarEmpleadoAsync(
        Empleado empleado,
        CancellationToken cancellationToken = default)
    {
        var existeEmpleado = await dbContext.Empleados
            .FirstOrDefaultAsync(
                e => e.EmpleadoId == empleado.EmpleadoId,
                cancellationToken);

        if (existeEmpleado == null)
            return false;

        existeEmpleado.Cedula = empleado.Cedula;
        existeEmpleado.EstadoId = empleado.EstadoId;
        existeEmpleado.Salario = empleado.Salario;

        await dbContext.SaveChangesAsync(cancellationToken);

        return true;
    }

    public async Task<List<EmpleadoDto>> ObtenerEmpleadosAsync(
        CancellationToken cancellationToken = default)
    {
        var empleados = await (
            from empleado in dbContext.Empleados.AsNoTracking()

            join persona in dbContext.Personas.AsNoTracking()
                on empleado.Cedula equals persona.Cedula

            join correo in dbContext.Correos.AsNoTracking()
                on persona.CorreoID equals (int?)correo.CorreoId
                into correos
            from correo in correos.DefaultIfEmpty()

            join estado in dbContext.Estados.AsNoTracking()
                on empleado.EstadoId equals estado.EstadoID
                into estados
            from estado in estados.DefaultIfEmpty()

            orderby persona.Nombre,
                    persona.Apellido1,
                    persona.Apellido2

            select new EmpleadoDto
            {
                EmpleadoId = empleado.EmpleadoId,
                Cedula = persona.Cedula,
                Nombre = persona.Nombre,
                Apellido1 = persona.Apellido1,
                Apellido2 = persona.Apellido2,
                Correo = correo != null ? correo.Email : null,
                Salario = empleado.Salario,
                EstadoId = empleado.EstadoId,
                EstadoNombre = estado != null
                    ? estado.NombreEstado
                    : null
            }
        ).ToListAsync(cancellationToken);

        return empleados;
    }
}


using Microsoft.EntityFrameworkCore;
using SGO.CADISA.Application.Objetos;
using SGO.CADISA.Infrastructure.Persistence;

namespace SGO.CADISA.Api;

public static class UsuarioPersonaService
{
    public static async Task<Persona> RegistrarPersonaAsync(
        CadisaDbContext db,
        string cedula,
        string nombre,
        string apellido1,
        string apellido2,
        string correo,
        CancellationToken ct = default)
    {
        cedula = cedula.Trim();
        nombre = nombre.Trim();
        apellido1 = apellido1.Trim();
        apellido2 = apellido2.Trim();
        correo = correo.Trim();

        if (string.IsNullOrWhiteSpace(cedula) ||
            string.IsNullOrWhiteSpace(nombre) ||
            string.IsNullOrWhiteSpace(apellido1) ||
            string.IsNullOrWhiteSpace(apellido2) ||
            string.IsNullOrWhiteSpace(correo))
        {
            throw new ArgumentException(
                "Los datos personales son obligatorios.");
        }

        var persona = await db.Personas
            .FirstOrDefaultAsync(
                p => p.Cedula == cedula, ct);

        if (persona is not null)
        {
            if (!string.Equals(
                    persona.Nombre,
                    nombre,
                    StringComparison.OrdinalIgnoreCase) ||
                !string.Equals(
                    persona.Apellido1,
                    apellido1,
                    StringComparison.OrdinalIgnoreCase) ||
                !string.Equals(
                    persona.Apellido2,
                    apellido2,
                    StringComparison.OrdinalIgnoreCase))
            {
                throw new InvalidOperationException(
                    "La cédula ya pertenece a una persona " +
                    "con datos diferentes.");
            }

            return persona;
        }

        var correoRegistro = await db.Correos
            .FirstOrDefaultAsync(
                c => c.Email == correo, ct);

        if (correoRegistro is null)
        {
            correoRegistro = new Correo
            {
                Email = correo,
                TipoCorreo = "Personal"
            };

            db.Correos.Add(correoRegistro);
            await db.SaveChangesAsync(ct);
        }

        persona = new Persona
        {
            Cedula = cedula,
            Nombre = nombre,
            Apellido1 = apellido1,
            Apellido2 = apellido2,
            CorreoID = correoRegistro.CorreoId
        };

        db.Personas.Add(persona);
        await db.SaveChangesAsync(ct);

        return persona;
    }

    public static async Task<int> VincularEmpleadoAsync(
        CadisaDbContext db,
        string cedula,
        CancellationToken ct = default)
    {
        var persona = await db.Personas
            .FirstOrDefaultAsync(
                p => p.Cedula == cedula, ct);

        if (persona is null)
        {
            throw new InvalidOperationException(
                "Primero debe existir la persona.");
        }

        var empleado = await db.Empleados
            .FirstOrDefaultAsync(
                e => e.Cedula == cedula, ct);

        if (empleado is not null)
            return empleado.EmpleadoId;

        // El estado se obtiene del catálogo existente.
        var estadoActivo = await db.Estados
            .Where(e => e.NombreEstado == "Activo")
            .Select(e => (int?)e.EstadoID)
            .FirstOrDefaultAsync(ct);

        if (estadoActivo is null)
        {
            throw new InvalidOperationException(
                "No existe un estado Activo configurado.");
        }

        empleado = new Empleado
        {
            Cedula = cedula,
            EstadoId = estadoActivo.Value
        };

        db.Empleados.Add(empleado);
        await db.SaveChangesAsync(ct);

        return empleado.EmpleadoId;
    }
}


using System.Globalization;
using System.Security.Claims;
using Microsoft.AspNetCore.Antiforgery;
using Microsoft.EntityFrameworkCore;
using SGO.CADISA.Api.Authorization;
using SGO.CADISA.Application.InterfazAD;
using SGO.CADISA.Application.LogicaNegocio.Clientes.Validaciones;
using SGO.CADISA.Application.Objetos;
using SGO.CADISA.Infrastructure.Persistence;

namespace SGO.CADISA.Api;

public static class EmpleadosEndpoints
{
    public static void MapEmpleadosEndpoints(
        this WebApplication app)
    {
        var grupo = app.MapGroup("/api/empleados")
            .RequireAuthorization(
                CadisaPolicies.OrderManagement);

        grupo.MapGet(
            "/",
            async (
                IEmpleadoAD empleadoAD,
                CancellationToken cancellationToken) =>
            {
                var empleados =
                    await empleadoAD.ObtenerEmpleadosAsync(
                        cancellationToken);

                return Results.Ok(empleados);
            });

        grupo.MapPut(
            "/{id:int}",
            ActualizarEmpleadoAsync)
            .RequireAuthorization(CadisaPolicies.AdministratorOnly);
    }

    private static async Task<IResult> ActualizarEmpleadoAsync(
        int id,
        ActualizarEmpleadoRequest request,
        HttpContext http,
        IAntiforgery antiforgery,
        CadisaDbContext db,
        ClaimsPrincipal principal,
        CancellationToken cancellationToken)
    {
        if (!await antiforgery.IsRequestValidAsync(http))
            return Results.BadRequest();

        var nombre = request.Nombre?.Trim() ?? string.Empty;
        var apellido1 = request.Apellido1?.Trim() ?? string.Empty;
        var apellido2 = request.Apellido2?.Trim() ?? string.Empty;
        var correoTexto = request.Correo?.Trim() ?? string.Empty;

        var errores = new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase);
        if (string.IsNullOrWhiteSpace(nombre) || nombre.Length > 100)
            errores["nombre"] = "Ingrese un nombre válido.";
        if (string.IsNullOrWhiteSpace(apellido1) || apellido1.Length > 100)
            errores["apellido1"] = "Ingrese el primer apellido.";
        if (apellido2.Length > 100)
            errores["apellido2"] = "El segundo apellido no puede superar 100 caracteres.";
        if (!string.IsNullOrWhiteSpace(correoTexto) && !ValidacionesUsuario.EsCorreoValido(correoTexto))
            errores["correo"] = "Ingrese un correo válido.";
        if (request.Salario is < 0 or > 9999999999.99m)
            errores["salario"] = "Ingrese un salario válido.";

        if (errores.Count > 0)
            return Results.BadRequest(new { mensaje = "Revise los datos.", errores });

        var empleado = await db.Empleados.FirstOrDefaultAsync(
            e => e.EmpleadoId == id, cancellationToken);
        if (empleado is null)
            return Results.NotFound();

        var persona = await db.Personas.FirstOrDefaultAsync(
            p => p.Cedula == empleado.Cedula, cancellationToken);
        if (persona is null)
            return Results.NotFound();

        var usuarioVinculado = await db.Users.FirstOrDefaultAsync(
            u => u.EmployeeId == id, cancellationToken);
        if (usuarioVinculado is not null && !string.IsNullOrWhiteSpace(correoTexto))
        {
            var correoNormalizado = correoTexto.ToUpperInvariant();
            var duplicado = await db.Users.AnyAsync(
                u => u.Id != usuarioVinculado.Id && u.NormalizedEmail == correoNormalizado,
                cancellationToken);
            if (duplicado)
                return Results.Conflict(new { mensaje = "Ese correo ya está registrado en otra cuenta de usuario." });
        }

        await using var transaction = await db.Database.BeginTransactionAsync(cancellationToken);
        try
        {
            persona.Nombre = nombre;
            persona.Apellido1 = apellido1;
            persona.Apellido2 = apellido2;

            if (!string.IsNullOrWhiteSpace(correoTexto))
            {
                var correo = await db.Correos.FirstOrDefaultAsync(
                    c => c.Email == correoTexto, cancellationToken);
                if (correo is null)
                {
                    correo = new Correo { Email = correoTexto, TipoCorreo = "Personal" };
                    db.Correos.Add(correo);
                    await db.SaveChangesAsync(cancellationToken);
                }
                persona.CorreoID = correo.CorreoId;
            }
            else if (usuarioVinculado is null)
            {
                persona.CorreoID = null;
            }

            empleado.Salario = request.Salario;

            if (usuarioVinculado is not null)
            {
                var fullName = string.Join(' ',
                    new[] { nombre, apellido1, apellido2 }.Where(p => !string.IsNullOrWhiteSpace(p)));
                if (ValidacionesUsuario.EsNombreValido(fullName))
                    usuarioVinculado.Name = fullName;
                if (!string.IsNullOrWhiteSpace(correoTexto))
                    usuarioVinculado.Email = correoTexto;
            }

            db.SecurityAudits.Add(new SecurityAudit
            {
                UserId = usuarioVinculado?.Id,
                ActorUserId = int.Parse(principal.FindFirstValue(ClaimTypes.NameIdentifier)!, CultureInfo.InvariantCulture),
                Event = "EmpleadoActualizado",
                Detail = $"Entidad=Empleado;EmpleadoID={id};Cedula={empleado.Cedula}"
            });

            await db.SaveChangesAsync(cancellationToken);
            await transaction.CommitAsync(cancellationToken);
        }
        catch (DbUpdateException)
        {
            return Results.Conflict(new { mensaje = "No se pudo actualizar el empleado; verifique los datos." });
        }

        return Results.Ok(new { mensaje = "Empleado actualizado correctamente." });
    }
}

public sealed record ActualizarEmpleadoRequest(
    string? Nombre,
    string? Apellido1,
    string? Apellido2,
    string? Correo,
    decimal? Salario);

using Microsoft.EntityFrameworkCore;
using SGO.CADISA.Application.InterfazAD;
using SGO.CADISA.Application.Objetos;

namespace SGO.CADISA.Infrastructure.Persistence.AccesoDatos;

public sealed class RegistroClienteAD(CadisaDbContext dbContext)
    : IRegistroClienteAD
{
    public async Task<bool> ExisteClientePorIdentificacionAsync(
        string identificacion,
        int tipoClienteId,
        CancellationToken cancellationToken = default)
    {
        if (tipoClienteId == 1)
        {
            return await dbContext.Clientes
                .AsNoTracking()
                .AnyAsync(
                    c => c.Cedula == identificacion,
                    cancellationToken);
        }

        if (tipoClienteId == 2)
        {
            return await (
                from cliente in dbContext.Clientes
                join empresa in dbContext.Empresas
                    on cliente.EmpresaID equals empresa.EmpresaID
                where empresa.Cedula == identificacion
                select cliente
            )
            .AsNoTracking()
            .AnyAsync(cancellationToken);
        }

        return false;
    }

    public async Task<int> RegistrarPersonaFisicaAsync(
        Persona persona,
        Telefono telefono,
        Correo correo,
        Direccion direccion,
        Cliente cliente,
        CancellationToken cancellationToken = default)
    {
        await using var transaccion =
            await dbContext.Database.BeginTransactionAsync(
                cancellationToken);

        try
        {
            await AsegurarTelefonoAsync(
                telefono,
                cancellationToken);

            var personaExistente =
                await dbContext.Personas
                    .SingleOrDefaultAsync(
                        p => p.Cedula == persona.Cedula,
                        cancellationToken);

            int correoId;

            if (personaExistente is null)
            {
                dbContext.Correos.Add(correo);
                dbContext.Direcciones.Add(direccion);

                await dbContext.SaveChangesAsync(
                    cancellationToken);

                correoId = correo.CorreoId;

                persona.NumeroTelefono = telefono.Numero;
                persona.CorreoID = correoId;
                persona.EstadoID = cliente.EstadoID;

                dbContext.Personas.Add(persona);
            }
            else
            {
                correoId =
                    await CrearOActualizarCorreoAsync(
                        personaExistente.CorreoID,
                        correo,
                        cancellationToken);

                dbContext.Direcciones.Add(direccion);

                personaExistente.Nombre = persona.Nombre;
                personaExistente.Apellido1 = persona.Apellido1;
                personaExistente.Apellido2 = persona.Apellido2;
                personaExistente.NumeroTelefono = telefono.Numero;
                personaExistente.CorreoID = correoId;
                personaExistente.EstadoID = cliente.EstadoID;
            }

            await dbContext.SaveChangesAsync(
                cancellationToken);

            cliente.Cedula = persona.Cedula;
            cliente.EmpresaID = null;
            cliente.DireccionID = direccion.DireccionID;

            dbContext.Clientes.Add(cliente);

            await dbContext.SaveChangesAsync(
                cancellationToken);

            await transaccion.CommitAsync(
                cancellationToken);

            return cliente.ClienteID;
        }
        catch
        {
            await transaccion.RollbackAsync(
                cancellationToken);

            throw;
        }
    }

    public async Task<int> RegistrarPersonaJuridicaAsync(
        Empresa empresa,
        Telefono telefono,
        Correo correo,
        Direccion direccion,
        Cliente cliente,
        CancellationToken cancellationToken = default)
    {
        await using var transaccion =
            await dbContext.Database.BeginTransactionAsync(
                cancellationToken);

        try
        {
            await AsegurarTelefonoAsync(
                telefono,
                cancellationToken);

            var empresaExistente =
                await dbContext.Empresas
                    .SingleOrDefaultAsync(
                        e => e.Cedula == empresa.Cedula,
                        cancellationToken);

            if (empresaExistente is null)
            {
                dbContext.Correos.Add(correo);
                dbContext.Direcciones.Add(direccion);

                await dbContext.SaveChangesAsync(
                    cancellationToken);

                empresa.NumeroTelefono = telefono.Numero;
                empresa.CorreoID = correo.CorreoId;
                empresa.DireccionID = direccion.DireccionID;
                empresa.EstadoID = cliente.EstadoID;

                dbContext.Empresas.Add(empresa);

                await dbContext.SaveChangesAsync(
                    cancellationToken);

                cliente.EmpresaID = empresa.EmpresaID;
            }
            else
            {
                var correoId =
                    await CrearOActualizarCorreoAsync(
                        empresaExistente.CorreoID,
                        correo,
                        cancellationToken);

                dbContext.Direcciones.Add(direccion);

                await dbContext.SaveChangesAsync(
                    cancellationToken);

                empresaExistente.RazonSocial =
                    empresa.RazonSocial;

                empresaExistente.NumeroTelefono =
                    telefono.Numero;

                empresaExistente.CorreoID = correoId;

                empresaExistente.DireccionID =
                    direccion.DireccionID;

                empresaExistente.EstadoID =
                    cliente.EstadoID;

                cliente.EmpresaID =
                    empresaExistente.EmpresaID;
            }

            cliente.Cedula = null;
            cliente.DireccionID = direccion.DireccionID;

            dbContext.Clientes.Add(cliente);

            await dbContext.SaveChangesAsync(
                cancellationToken);

            await transaccion.CommitAsync(
                cancellationToken);

            return cliente.ClienteID;
        }
        catch
        {
            await transaccion.RollbackAsync(
                cancellationToken);

            throw;
        }
    }

    public async Task<bool> ExisteDistritoAsync(
        int distritoId,
        CancellationToken cancellationToken = default)
        => await dbContext.Distritos
            .AsNoTracking()
            .AnyAsync(d => d.DistritoID == distritoId, cancellationToken);

    public async Task<int?> ObtenerEstadoActivoClienteAsync(
        CancellationToken cancellationToken = default)
        => await (
            from estado in dbContext.Estados.AsNoTracking()
            join categoria in dbContext.StateCategories.AsNoTracking()
                on estado.CategoriaEstadoID equals categoria.Id
            where categoria.Name == "Cliente" && estado.NombreEstado == "Activo"
            select (int?)estado.EstadoID
        ).FirstOrDefaultAsync(cancellationToken);

    public async Task<bool> ExisteTipoPagoAsync(
        int tipoPagoId,
        CancellationToken cancellationToken = default)
        => await dbContext.TiposPago
            .AsNoTracking()
            .AnyAsync(t => t.TipoPagoID == tipoPagoId, cancellationToken);

    private async Task AsegurarTelefonoAsync(
        Telefono telefono,
        CancellationToken cancellationToken)
    {
        var existe =
            await dbContext.Telefonos
                .AnyAsync(
                    t => t.Numero == telefono.Numero,
                    cancellationToken);

        if (!existe)
        {
            dbContext.Telefonos.Add(telefono);

            await dbContext.SaveChangesAsync(
                cancellationToken);
        }
    }

    private async Task<int> CrearOActualizarCorreoAsync(
        int? correoIdActual,
        Correo correo,
        CancellationToken cancellationToken)
    {
        if (correoIdActual.HasValue)
        {
            var correoExistente =
                await dbContext.Correos
                    .SingleOrDefaultAsync(
                        c => c.CorreoId == correoIdActual.Value,
                        cancellationToken);

            if (correoExistente is not null)
            {
                correoExistente.Email = correo.Email;
                correoExistente.TipoCorreo = correo.TipoCorreo;

                await dbContext.SaveChangesAsync(
                    cancellationToken);

                return correoExistente.CorreoId;
            }
        }

        dbContext.Correos.Add(correo);

        await dbContext.SaveChangesAsync(
            cancellationToken);

        return correo.CorreoId;
    }
}

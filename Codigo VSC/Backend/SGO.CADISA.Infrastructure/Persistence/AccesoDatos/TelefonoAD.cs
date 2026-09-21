using Microsoft.EntityFrameworkCore;
using SGO.CADISA.Application.InterfazAD;
using SGO.CADISA.Application.Objetos;

namespace SGO.CADISA.Infrastructure.Persistence.AccesoDatos;

public sealed class TelefonoAD(CadisaDbContext dbContext) : ITelefonoAD
{
    public async Task<string> AgregarTelefonoAsync(
        Telefono telefono,
        CancellationToken cancellationToken = default)
    {
        dbContext.Telefonos.Add(telefono);

        await dbContext.SaveChangesAsync(cancellationToken);

        return telefono.Numero;
    }

    public async Task<Telefono?> ObtenerTelefonoPorNumeroAsync(
        string numero,
        CancellationToken cancellationToken = default)
    {
        return await dbContext.Telefonos
            .AsNoTracking()
            .SingleOrDefaultAsync(
                telefono => telefono.Numero == numero,
                cancellationToken);
    }

    public async Task<bool> EditarTelefonoAsync(
        Telefono telefono,
        CancellationToken cancellationToken = default)
    {
        var existeTelefono = await dbContext.Telefonos
            .FirstOrDefaultAsync(
                actual => actual.Numero == telefono.Numero,
                cancellationToken);

        if (existeTelefono is null)
        {
            return false;
        }

        existeTelefono.Numero = telefono.Numero;

        await dbContext.SaveChangesAsync(cancellationToken);

        return true;
    }
}

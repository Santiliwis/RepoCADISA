using Microsoft.EntityFrameworkCore;
using SGO.CADISA.Application.InterfazAD;
using SGO.CADISA.Application.Objetos;

namespace SGO.CADISA.Infrastructure.Persistence.AccesoDatos;

public sealed class CorreoAD(CadisaDbContext dbContext) : ICorreoAD
{
    public async Task<int> AgregarCorreoAsync(
        Correo correo,
        CancellationToken cancellationToken = default)
    {
        dbContext.Correos.Add(correo);

        await dbContext.SaveChangesAsync(cancellationToken);

        return correo.CorreoId;
    }

    public async Task<Correo?> ObtenerCorreoPorIdAsync(
        int correoId,
        CancellationToken cancellationToken = default)
    {
        return await dbContext.Correos.FindAsync(new object[] { correoId }, cancellationToken);
    }

    public async Task<bool> EditarCorreoAsync(
        Correo correo,
        CancellationToken cancellationToken = default)
    {
        var existeCorreo = await dbContext.Correos
            .FirstOrDefaultAsync(
            actual => actual.CorreoId == correo.CorreoId,
            cancellationToken);

        if (existeCorreo != null)
        {
            existeCorreo.Email = correo.Email;
            await dbContext.SaveChangesAsync(cancellationToken);
            return true;
        }
        else
        {
            return false;
        }
    }
}
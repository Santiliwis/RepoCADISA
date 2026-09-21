using Microsoft.EntityFrameworkCore;
using SGO.CADISA.Application.InterfazAD;
using SGO.CADISA.Application.Objetos;
using SGO.CADISA.Infrastructure.Persistence;

namespace SGO.CADISA.Infrastructure.Persistence.AccesoDatos;

public sealed class PersonaAD(CadisaDbContext dbContext) : IPersonaAD
{
    public async Task<string> AgregarPersonaAsync(
        Persona persona,
        CancellationToken cancellationToken = default)
    {
        dbContext.Personas.Add(persona);

        await dbContext.SaveChangesAsync(cancellationToken);

        return persona.Cedula;
    }
    
    public async Task<Persona?> ObtenerPorCedulaAsync(
        string cedula,
        CancellationToken cancellationToken = default)
    {
        return await dbContext.Personas.AsNoTracking()
        .SingleOrDefaultAsync(
                persona => persona.Cedula == cedula,
                cancellationToken);
    }

    public async Task<bool> EditarPersonaAsync(
        Persona persona,
        CancellationToken cancellationToken = default)
    {
        dbContext.Personas.Update(persona);

        await dbContext.SaveChangesAsync(cancellationToken);

        return true;
    }
}

using Microsoft.EntityFrameworkCore;
using SGO.CADISA.Application.InterfazAD;
using SGO.CADISA.Application.Objetos;

namespace SGO.CADISA.Infrastructure.Persistence.AccesoDatos;

public sealed class EstadoAD(CadisaDbContext dbContext) : IEstadoAD
{
    public async Task<int> AgregarEstadoAsync(
        Estado estado,
        CancellationToken cancellationToken = default)
    {
        dbContext.Estados.Add(estado);

        await dbContext.SaveChangesAsync(cancellationToken);

        return estado.EstadoID;
    }

    public async Task<Estado?> ObtenerEstadoPorIdAsync(
        int estadoId,
        CancellationToken cancellationToken = default)
    {
        return await dbContext.Estados
            .AsNoTracking()
            .SingleOrDefaultAsync(
                estado => estado.EstadoID == estadoId,
                cancellationToken);
    }

    public async Task<bool> EditarEstadoAsync(
        Estado estado,
        CancellationToken cancellationToken = default)
    {
        var existeEstado = await dbContext.Estados
            .FirstOrDefaultAsync(
                actual => actual.EstadoID == estado.EstadoID,
                cancellationToken);

        if (existeEstado is null)
        {
            return false;
        }

        existeEstado.CategoriaEstadoID = estado.CategoriaEstadoID;
        existeEstado.NombreEstado = estado.NombreEstado;
        existeEstado.Descripcion = estado.Descripcion;

        await dbContext.SaveChangesAsync(cancellationToken);

        return true;
    }
}

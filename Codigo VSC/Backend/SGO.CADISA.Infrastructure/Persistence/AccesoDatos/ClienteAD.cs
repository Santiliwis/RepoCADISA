using Microsoft.EntityFrameworkCore;
using SGO.CADISA.Application.InterfazAD;
using SGO.CADISA.Application.Objetos;

namespace SGO.CADISA.Infrastructure.Persistence.AccesoDatos;

public sealed class ClienteAD(CadisaDbContext dbContext) : IClienteAD
{
    public async Task<int> AgregarClienteAsync(
        Cliente cliente,
        CancellationToken cancellationToken = default)
    {
        dbContext.Clientes.Add(cliente);

        await dbContext.SaveChangesAsync(cancellationToken);

        return cliente.ClienteID;
    }

    public async Task<Cliente?> ObtenerClientePorCedulaAsync(
        string cedula,
        CancellationToken cancellationToken = default)
    {
        return await dbContext.Clientes
            .AsNoTracking()
            .SingleOrDefaultAsync(
                cliente => cliente.Cedula == cedula,
                cancellationToken);
    }

    public async Task<Cliente?> ObtenerClientePorIdAsync(
        int clienteId,
        CancellationToken cancellationToken = default)
    {
        return await dbContext.Clientes
            .AsNoTracking()
            .SingleOrDefaultAsync(
                cliente => cliente.ClienteID == clienteId,
                cancellationToken);
    }
}
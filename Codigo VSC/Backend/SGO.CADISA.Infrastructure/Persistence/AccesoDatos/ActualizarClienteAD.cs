using Microsoft.EntityFrameworkCore;
using SGO.CADISA.Application.InterfazAD;
using SGO.CADISA.Application.Objetos;

namespace SGO.CADISA.Infrastructure.Persistence.AccesoDatos;

public sealed class ActualizarClienteAD(CadisaDbContext dbContext)
    : IActualizarClienteAD
{
    public async Task<ClienteBusquedaResultado?> ObtenerPorIdAsync(
        int clienteId,
        CancellationToken cancellationToken = default)
    {
        var cliente = await dbContext.Clientes
            .AsNoTracking()
            .SingleOrDefaultAsync(
                c => c.ClienteID == clienteId,
                cancellationToken);

        if (cliente is null)
            return null;

        FilaClienteDetalle? fila;

        if (cliente.TipoClienteID == 1)
        {
            fila = await (
                from c in dbContext.Clientes.AsNoTracking()
                join persona in dbContext.Personas.AsNoTracking()
                    on c.Cedula equals persona.Cedula
                join correo in dbContext.Correos.AsNoTracking()
                    on persona.CorreoID equals (int?)correo.CorreoId
                join direccion in dbContext.Direcciones.AsNoTracking()
                    on c.DireccionID equals (int?)direccion.DireccionID
                join distrito in dbContext.Distritos.AsNoTracking()
                    on direccion.DistritoID equals distrito.DistritoID
                join canton in dbContext.Cantones.AsNoTracking()
                    on distrito.CantonID equals canton.CantonID
                join provincia in dbContext.Provincias.AsNoTracking()
                    on canton.ProvinciaID equals provincia.ProvinciaID
                join estado in dbContext.Estados.AsNoTracking()
                    on c.EstadoID equals (int?)estado.EstadoID
                join tipoPago in dbContext.TiposPago.AsNoTracking()
                    on c.TipoPagoID equals (int?)tipoPago.TipoPagoID
                where c.ClienteID == clienteId
                select new FilaClienteDetalle
                {
                    ClienteID = c.ClienteID,
                    TipoClienteID = c.TipoClienteID,
                    TipoCliente = "Persona física",
                    Identificacion = persona.Cedula,
                    Nombre = persona.Nombre + " "
                        + persona.Apellido1 + " "
                        + persona.Apellido2,
                    Telefono = persona.NumeroTelefono ?? string.Empty,
                    Correo = correo.Email,
                    EstadoID = c.EstadoID,
                    Estado = estado.NombreEstado,
                    TipoPagoID = c.TipoPagoID,
                    TipoPago = tipoPago.Descripcion,
                    DireccionID = direccion.DireccionID,
                    ProvinciaID = provincia.ProvinciaID,
                    Provincia = provincia.NombreProvincia,
                    CantonID = canton.CantonID,
                    Canton = canton.NombreCanton,
                    DistritoID = distrito.DistritoID,
                    Distrito = distrito.NombreDistrito,
                    DireccionExacta = direccion.DireccionExacta ?? string.Empty
                }
            ).SingleOrDefaultAsync(cancellationToken);
        }
        else
        {
            fila = await (
                from c in dbContext.Clientes.AsNoTracking()
                join empresa in dbContext.Empresas.AsNoTracking()
                    on c.EmpresaID equals (int?)empresa.EmpresaID
                join correo in dbContext.Correos.AsNoTracking()
                    on empresa.CorreoID equals (int?)correo.CorreoId
                join direccion in dbContext.Direcciones.AsNoTracking()
                    on c.DireccionID equals (int?)direccion.DireccionID
                join distrito in dbContext.Distritos.AsNoTracking()
                    on direccion.DistritoID equals distrito.DistritoID
                join canton in dbContext.Cantones.AsNoTracking()
                    on distrito.CantonID equals canton.CantonID
                join provincia in dbContext.Provincias.AsNoTracking()
                    on canton.ProvinciaID equals provincia.ProvinciaID
                join estado in dbContext.Estados.AsNoTracking()
                    on c.EstadoID equals (int?)estado.EstadoID
                join tipoPago in dbContext.TiposPago.AsNoTracking()
                    on c.TipoPagoID equals (int?)tipoPago.TipoPagoID
                where c.ClienteID == clienteId
                select new FilaClienteDetalle
                {
                    ClienteID = c.ClienteID,
                    TipoClienteID = c.TipoClienteID,
                    TipoCliente = "Persona jurídica",
                    Identificacion = empresa.Cedula ?? string.Empty,
                    Nombre = empresa.RazonSocial ?? string.Empty,
                    Telefono = empresa.NumeroTelefono ?? string.Empty,
                    Correo = correo.Email,
                    EstadoID = c.EstadoID,
                    Estado = estado.NombreEstado,
                    TipoPagoID = c.TipoPagoID,
                    TipoPago = tipoPago.Descripcion,
                    DireccionID = direccion.DireccionID,
                    ProvinciaID = provincia.ProvinciaID,
                    Provincia = provincia.NombreProvincia,
                    CantonID = canton.CantonID,
                    Canton = canton.NombreCanton,
                    DistritoID = distrito.DistritoID,
                    Distrito = distrito.NombreDistrito,
                    DireccionExacta = direccion.DireccionExacta ?? string.Empty
                }
            ).SingleOrDefaultAsync(cancellationToken);
        }

        if (fila is null)
            return null;

        return MapearCliente(fila);
    }

    public async Task<bool> ExisteIdentificacionEnOtroClienteAsync(
        int clienteId,
        string identificacion,
        CancellationToken cancellationToken = default)
    {
        var tipoClienteId = await dbContext.Clientes
            .AsNoTracking()
            .Where(c => c.ClienteID == clienteId)
            .Select(c => c.TipoClienteID)
            .SingleOrDefaultAsync(cancellationToken);

        if (tipoClienteId == 1)
        {
            return await dbContext.Clientes
                .AsNoTracking()
                .AnyAsync(
                    c => c.ClienteID != clienteId
                        && c.Cedula == identificacion,
                    cancellationToken);
        }

        if (tipoClienteId == 2)
        {
            return await (
                from cliente in dbContext.Clientes.AsNoTracking()
                join empresa in dbContext.Empresas.AsNoTracking()
                    on cliente.EmpresaID equals (int?)empresa.EmpresaID
                where cliente.ClienteID != clienteId
                    && empresa.Cedula == identificacion
                select cliente.ClienteID
            ).AnyAsync(cancellationToken);
        }

        return false;
    }

    public async Task<List<CambioCliente>?> ActualizarAsync(
        int clienteId,
        ActualizarClienteRequest request,
        int usuarioId,
        CancellationToken cancellationToken = default)
    {
        await using var transaccion =
            await dbContext.Database.BeginTransactionAsync(
                cancellationToken);

        try
        {
            var cliente = await dbContext.Clientes
                .SingleOrDefaultAsync(
                    c => c.ClienteID == clienteId,
                    cancellationToken);

            if (cliente is null)
                return null;

            var cambios = new List<CambioCliente>();

            if (cliente.TipoClienteID == 1)
            {
                var persona = await dbContext.Personas
                    .SingleAsync(
                        p => p.Cedula == cliente.Cedula,
                        cancellationToken);

                await ActualizarPersonaAsync(
                    persona,
                    request,
                    cambios,
                    cancellationToken);
            }
            else if (cliente.TipoClienteID == 2)
            {
                var empresa = await dbContext.Empresas
                    .SingleAsync(
                        e => e.EmpresaID == cliente.EmpresaID,
                        cancellationToken);

                await ActualizarEmpresaAsync(
                    empresa,
                    request,
                    cambios,
                    cancellationToken);
            }

            await ActualizarDireccionAsync(
                cliente,
                request,
                cambios,
                cancellationToken);

            if (cliente.TipoPagoID != request.TipoPagoID)
            {
                cambios.Add(new CambioCliente
{
                Campo = "Condición de pago",
                ValorAnterior =
                    cliente.TipoPagoID?.ToString(
                        System.Globalization.CultureInfo.InvariantCulture)
                    ?? string.Empty,
                ValorNuevo =
                    request.TipoPagoID.ToString(
                        System.Globalization.CultureInfo.InvariantCulture)
            });
                cliente.TipoPagoID =
                    request.TipoPagoID;
            }

            foreach (var cambio in cambios)
            {
                dbContext.SecurityAudits.Add(
                    new SecurityAudit
                    {
                        ActorUserId = usuarioId,
                        Event = "ClienteActualizado",
                        Detail = CrearDetalleAuditoria(
                            clienteId,
                            cambio),
                        AtUtc = DateTime.UtcNow
                    });
            }

            await dbContext.SaveChangesAsync(
                cancellationToken);

            await transaccion.CommitAsync(
                cancellationToken);

            return cambios;
        }
        catch
        {
            await transaccion.RollbackAsync(
                cancellationToken);

            throw;
        }
    }

    private async Task ActualizarPersonaAsync(
        Persona persona,
        ActualizarClienteRequest request,
        List<CambioCliente> cambios,
        CancellationToken cancellationToken)
    {
        if (!string.Equals(
            persona.NumeroTelefono,
            request.Telefono,
            StringComparison.Ordinal))
        {
            cambios.Add(new CambioCliente
            {
                Campo = "Teléfono",
                ValorAnterior =
                    persona.NumeroTelefono
                    ?? string.Empty,
                ValorNuevo = request.Telefono
            });

            await AsegurarTelefonoAsync(
                request.Telefono,
                cancellationToken);

            persona.NumeroTelefono =
                request.Telefono;
        }

        var correoActual =
            persona.CorreoID.HasValue
                ? await dbContext.Correos
                    .SingleOrDefaultAsync(
                        c =>
                            c.CorreoId
                            == persona.CorreoID.Value,
                        cancellationToken)
                : null;

        var correoAnterior =
            correoActual?.Email
            ?? string.Empty;

        if (!string.Equals(
            correoAnterior,
            request.Correo,
            StringComparison.OrdinalIgnoreCase))
        {
            cambios.Add(new CambioCliente
            {
                Campo = "Correo",
                ValorAnterior = correoAnterior,
                ValorNuevo = request.Correo
            });

            var nuevoCorreo = new Correo
            {
                Email = request.Correo,
                TipoCorreo = "Principal"
            };

            dbContext.Correos.Add(
                nuevoCorreo);

            await dbContext.SaveChangesAsync(
                cancellationToken);

            persona.CorreoID =
                nuevoCorreo.CorreoId;
        }
    }

    private async Task ActualizarEmpresaAsync(
        Empresa empresa,
        ActualizarClienteRequest request,
        List<CambioCliente> cambios,
        CancellationToken cancellationToken)
    {
        if (!string.Equals(
            empresa.NumeroTelefono,
            request.Telefono,
            StringComparison.Ordinal))
        {
            cambios.Add(new CambioCliente
            {
                Campo = "Teléfono",
                ValorAnterior =
                    empresa.NumeroTelefono
                    ?? string.Empty,
                ValorNuevo = request.Telefono
            });

            await AsegurarTelefonoAsync(
                request.Telefono,
                cancellationToken);

            empresa.NumeroTelefono =
                request.Telefono;
        }

        var correoActual =
            empresa.CorreoID.HasValue
                ? await dbContext.Correos
                    .SingleOrDefaultAsync(
                        c =>
                            c.CorreoId
                            == empresa.CorreoID.Value,
                        cancellationToken)
                : null;

        var correoAnterior =
            correoActual?.Email
            ?? string.Empty;

        if (!string.Equals(
            correoAnterior,
            request.Correo,
            StringComparison.OrdinalIgnoreCase))
        {
            cambios.Add(new CambioCliente
            {
                Campo = "Correo",
                ValorAnterior = correoAnterior,
                ValorNuevo = request.Correo
            });

            var nuevoCorreo = new Correo
            {
                Email = request.Correo,
                TipoCorreo = "Principal"
            };

            dbContext.Correos.Add(
                nuevoCorreo);

            await dbContext.SaveChangesAsync(
                cancellationToken);

            empresa.CorreoID =
                nuevoCorreo.CorreoId;
        }
    }

    private async Task ActualizarDireccionAsync(
        Cliente cliente,
        ActualizarClienteRequest request,
        List<CambioCliente> cambios,
        CancellationToken cancellationToken)
    {
        var direccionActual =
            cliente.DireccionID.HasValue
                ? await dbContext.Direcciones
                    .SingleOrDefaultAsync(
                        d =>
                            d.DireccionID
                            == cliente.DireccionID.Value,
                        cancellationToken)
                : null;

        var cambioDireccion =
            direccionActual is null
            || direccionActual.DistritoID
                != request.DistritoID
            || !string.Equals(
                direccionActual.DireccionExacta
                    ?? string.Empty,
                request.DireccionExacta,
                StringComparison.Ordinal);

        if (!cambioDireccion)
            return;

        cambios.Add(new CambioCliente
        {
            Campo = "Dirección",

            ValorAnterior =
                direccionActual is null
                    ? string.Empty
                    : $"DistritoID={direccionActual.DistritoID}; "
                        + $"{direccionActual.DireccionExacta}",

            ValorNuevo =
                $"DistritoID={request.DistritoID}; "
                + $"{request.DireccionExacta}"
        });

        var nuevaDireccion =
            new Direccion
            {
                DistritoID =
                    request.DistritoID,

                DireccionExacta =
                    request.DireccionExacta
            };

        dbContext.Direcciones.Add(
            nuevaDireccion);

        await dbContext.SaveChangesAsync(
            cancellationToken);

        cliente.DireccionID =
            nuevaDireccion.DireccionID;

        if (cliente.TipoClienteID == 2
            && cliente.EmpresaID.HasValue)
        {
            var empresa =
                await dbContext.Empresas
                    .SingleAsync(
                        e =>
                            e.EmpresaID
                            == cliente.EmpresaID.Value,
                        cancellationToken);

            empresa.DireccionID =
                nuevaDireccion.DireccionID;
        }
    }

    private async Task AsegurarTelefonoAsync(
        string telefono,
        CancellationToken cancellationToken)
    {
        var existe =
            await dbContext.Telefonos
                .AnyAsync(
                    t => t.Numero == telefono,
                    cancellationToken);

        if (existe)
            return;

        dbContext.Telefonos.Add(
            new Telefono
            {
                Numero = telefono,
                TipoNumero = "Principal"
            });

        await dbContext.SaveChangesAsync(
            cancellationToken);
    }

    private static string CrearDetalleAuditoria(
        int clienteId,
        CambioCliente cambio)
    {
        return
            $"ClienteID={clienteId}; "
            + $"Campo={cambio.Campo}; "
            + $"Anterior={cambio.ValorAnterior}; "
            + $"Nuevo={cambio.ValorNuevo}";
    }

    private static ClienteBusquedaResultado MapearCliente(
        FilaClienteDetalle fila)
    {
        return new ClienteBusquedaResultado
        {
            ClienteID = fila.ClienteID,
            TipoClienteID = fila.TipoClienteID,
            TipoCliente = fila.TipoCliente,
            Identificacion = fila.Identificacion,
            Nombre = fila.Nombre.Trim(),
            Telefono = fila.Telefono,
            Correo = fila.Correo,
            EstadoID = fila.EstadoID,
            Estado = fila.Estado,
            TipoPagoID = fila.TipoPagoID,
            TipoPago = fila.TipoPago,

            Direcciones =
            [
                new DireccionClienteBusqueda
                {
                    DireccionID =
                        fila.DireccionID,

                    ProvinciaID =
                        fila.ProvinciaID,

                    Provincia =
                        fila.Provincia,

                    CantonID =
                        fila.CantonID,

                    Canton =
                        fila.Canton,

                    DistritoID =
                        fila.DistritoID,

                    Distrito =
                        fila.Distrito,

                    DireccionExacta =
                        fila.DireccionExacta
                }
            ]
        };
    }

    private sealed class FilaClienteDetalle
    {
        public int ClienteID { get; set; }

        public int TipoClienteID { get; set; }

        public string TipoCliente { get; set; }
            = string.Empty;

        public string Identificacion { get; set; }
            = string.Empty;

        public string Nombre { get; set; }
            = string.Empty;

        public string Telefono { get; set; }
            = string.Empty;

        public string Correo { get; set; }
            = string.Empty;

        public int? EstadoID { get; set; }

        public string Estado { get; set; }
            = string.Empty;

        public int? TipoPagoID { get; set; }

        public string TipoPago { get; set; }
            = string.Empty;

        public int DireccionID { get; set; }

        public int ProvinciaID { get; set; }

        public string Provincia { get; set; }
            = string.Empty;

        public int CantonID { get; set; }

        public string Canton { get; set; }
            = string.Empty;

        public int DistritoID { get; set; }

        public string Distrito { get; set; }
            = string.Empty;

        public string DireccionExacta { get; set; }
            = string.Empty;
    }
}
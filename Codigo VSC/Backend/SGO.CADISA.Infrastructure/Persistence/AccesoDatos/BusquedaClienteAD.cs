using Microsoft.EntityFrameworkCore;
using SGO.CADISA.Application.InterfazAD;
using SGO.CADISA.Application.Objetos;

namespace SGO.CADISA.Infrastructure.Persistence.AccesoDatos;

public sealed class BusquedaClienteAD(CadisaDbContext dbContext)
    : IBusquedaClienteAD
{
    public async Task<ResultadoBusquedaClientes> BuscarAsync(
        BuscarClientesFiltro filtro,
        CancellationToken cancellationToken = default)
    {
        var termino = (filtro.Termino ?? string.Empty).Trim();

        var pagina = Math.Max(1, filtro.Pagina);

        var tamanoPagina = Math.Clamp(
            filtro.TamanoPagina,
            1,
            50);

        var incluirPersonas = filtro.TipoClienteId is null or 1;
        var incluirEmpresas = filtro.TipoClienteId is null or 2;

        // Si existe una coincidencia exacta (cédula, teléfono o correo),
        // se muestran únicamente las exactas.
        // RQNF-005: se consultan primero por igualdad, con índices,
        // para no recorrer todos los clientes en la búsqueda más frecuente.
        // Sin término no hay coincidencia exacta posible: se listan todos.
        var coincidencias = new List<FilaBusquedaCliente>();
        if (!string.IsNullOrWhiteSpace(termino))
        {
            if (incluirPersonas)
                coincidencias.AddRange(await BuscarPersonas(termino, exacta: true).ToListAsync(cancellationToken));
            if (incluirEmpresas)
                coincidencias.AddRange(await BuscarEmpresas(termino, exacta: true).ToListAsync(cancellationToken));
        }

        var hayCoincidenciaExacta =
            coincidencias.Count > 0;

        if (!hayCoincidenciaExacta)
        {
            // Dos consultas separadas: con términos amplios, unirlas en
            // una sola (UNION ALL) resultó más lenta en la medición.
            var personas = incluirPersonas
                ? await BuscarPersonas(termino, exacta: false)
                    .ToListAsync(cancellationToken)
                : [];

            var empresas = incluirEmpresas
                ? await BuscarEmpresas(termino, exacta: false)
                    .ToListAsync(cancellationToken)
                : [];

            coincidencias =
                personas
                    .Concat(empresas)
                    .ToList();
        }

        if (!string.IsNullOrWhiteSpace(filtro.Estado))
        {
            coincidencias = coincidencias
                .Where(c => string.Equals(c.Estado, filtro.Estado.Trim(), StringComparison.OrdinalIgnoreCase))
                .ToList();
        }

        coincidencias =
            coincidencias
                .OrderBy(c => c.Nombre)
                .ThenBy(c => c.Identificacion)
                .ToList();

        var totalRegistros =
            coincidencias.Count;

        var totalPaginas =
            totalRegistros == 0
                ? 0
                : (int)Math.Ceiling(
                    totalRegistros
                    / (double)tamanoPagina);

        var clientes =
            coincidencias
                .Skip(
                    (pagina - 1)
                    * tamanoPagina)
                .Take(tamanoPagina)
                .Select(MapearResultado)
                .ToList();

        return new ResultadoBusquedaClientes
        {
            Clientes = clientes,

            Pagina = pagina,

            TamanoPagina = tamanoPagina,

            TotalRegistros = totalRegistros,

            TotalPaginas = totalPaginas,

            CoincidenciaExacta =
                hayCoincidenciaExacta
        };
    }

    // PERSONAS FÍSICAS
    private IQueryable<FilaBusquedaCliente> BuscarPersonas(
        string termino,
        bool exacta)
    {
        var personas =
            dbContext.Personas.AsNoTracking();

        var correos = CorreosIguales(termino);

        // El filtro se aplica sobre Persona antes de unir
        // las demás tablas, para que SQL Server descarte
        // primero los clientes que no coinciden.
        personas =
            exacta
                ? personas.Where(persona =>
                    persona.Cedula == termino
                    || persona.NumeroTelefono == termino
                    || correos.Contains(persona.CorreoID))
                : personas.Where(persona =>
                    (persona.Nombre + " "
                        + persona.Apellido1 + " "
                        + persona.Apellido2)
                    .Contains(termino));

        return
            from persona in personas

            join cliente in dbContext.Clientes.AsNoTracking()
                on persona.Cedula equals cliente.Cedula

            join correo in dbContext.Correos.AsNoTracking()
                on persona.CorreoID equals (int?)correo.CorreoId

            join direccion in dbContext.Direcciones.AsNoTracking()
                on cliente.DireccionID equals (int?)direccion.DireccionID

            join distrito in dbContext.Distritos.AsNoTracking()
                on direccion.DistritoID equals distrito.DistritoID

            join canton in dbContext.Cantones.AsNoTracking()
                on distrito.CantonID equals canton.CantonID

            join provincia in dbContext.Provincias.AsNoTracking()
                on canton.ProvinciaID equals provincia.ProvinciaID

            join estado in dbContext.Estados.AsNoTracking()
                on cliente.EstadoID equals (int?)estado.EstadoID

            join tipoPago in dbContext.TiposPago.AsNoTracking()
                on cliente.TipoPagoID equals (int?)tipoPago.TipoPagoID

            where cliente.TipoClienteID == 1

            select new FilaBusquedaCliente
            {
                ClienteID = cliente.ClienteID,

                TipoClienteID = cliente.TipoClienteID,

                TipoCliente = "Persona física",

                Identificacion = persona.Cedula,

                Nombre =
                    persona.Nombre + " "
                    + persona.Apellido1 + " "
                    + persona.Apellido2,

                Telefono =
                    persona.NumeroTelefono ?? string.Empty,

                Correo = correo.Email,

                EstadoID = cliente.EstadoID,

                Estado = estado.NombreEstado,

                TipoPagoID = cliente.TipoPagoID,

                TipoPago = tipoPago.Descripcion,

                DireccionID = direccion.DireccionID,

                ProvinciaID = provincia.ProvinciaID,

                Provincia = provincia.NombreProvincia,

                CantonID = canton.CantonID,

                Canton = canton.NombreCanton,

                DistritoID = distrito.DistritoID,

                Distrito = distrito.NombreDistrito,

                DireccionExacta =
                    direccion.DireccionExacta
                    ?? string.Empty
            };
    }

    // PERSONAS JURÍDICAS
    private IQueryable<FilaBusquedaCliente> BuscarEmpresas(
        string termino,
        bool exacta)
    {
        var empresas =
            dbContext.Empresas.AsNoTracking();

        var correos = CorreosIguales(termino);

        empresas =
            exacta
                ? empresas.Where(empresa =>
                    empresa.Cedula == termino
                    || empresa.NumeroTelefono == termino
                    || correos.Contains(empresa.CorreoID))
                : empresas.Where(empresa =>
                    empresa.RazonSocial != null
                    && empresa.RazonSocial.Contains(termino));

        return
            from empresa in empresas

            join cliente in dbContext.Clientes.AsNoTracking()
                on (int?)empresa.EmpresaID equals cliente.EmpresaID

            join correo in dbContext.Correos.AsNoTracking()
                on empresa.CorreoID equals (int?)correo.CorreoId

            join direccion in dbContext.Direcciones.AsNoTracking()
                on cliente.DireccionID equals (int?)direccion.DireccionID

            join distrito in dbContext.Distritos.AsNoTracking()
                on direccion.DistritoID equals distrito.DistritoID

            join canton in dbContext.Cantones.AsNoTracking()
                on distrito.CantonID equals canton.CantonID

            join provincia in dbContext.Provincias.AsNoTracking()
                on canton.ProvinciaID equals provincia.ProvinciaID

            join estado in dbContext.Estados.AsNoTracking()
                on cliente.EstadoID equals (int?)estado.EstadoID

            join tipoPago in dbContext.TiposPago.AsNoTracking()
                on cliente.TipoPagoID equals (int?)tipoPago.TipoPagoID

            where cliente.TipoClienteID == 2

            select new FilaBusquedaCliente
            {
                ClienteID = cliente.ClienteID,

                TipoClienteID = cliente.TipoClienteID,

                TipoCliente = "Persona jurídica",

                Identificacion =
                    empresa.Cedula ?? string.Empty,

                Nombre =
                    empresa.RazonSocial ?? string.Empty,

                Telefono =
                    empresa.NumeroTelefono
                    ?? string.Empty,

                Correo = correo.Email,

                EstadoID = cliente.EstadoID,

                Estado = estado.NombreEstado,

                TipoPagoID = cliente.TipoPagoID,

                TipoPago = tipoPago.Descripcion,

                DireccionID = direccion.DireccionID,

                ProvinciaID = provincia.ProvinciaID,

                Provincia = provincia.NombreProvincia,

                CantonID = canton.CantonID,

                Canton = canton.NombreCanton,

                DistritoID = distrito.DistritoID,

                Distrito = distrito.NombreDistrito,

                DireccionExacta =
                    direccion.DireccionExacta
                    ?? string.Empty
            };
    }

    private IQueryable<int?> CorreosIguales(string termino) =>
        dbContext.Correos
            .AsNoTracking()
            .Where(correo => correo.Email == termino)
            .Select(correo => (int?)correo.CorreoId);

    private static ClienteBusquedaResultado MapearResultado(
        FilaBusquedaCliente fila)
    {
        var cliente =
            new ClienteBusquedaResultado
            {
                ClienteID = fila.ClienteID,

                TipoClienteID =
                    fila.TipoClienteID,

                TipoCliente =
                    fila.TipoCliente,

                Identificacion =
                    fila.Identificacion,

                Nombre =
                    fila.Nombre.Trim(),

                Telefono =
                    fila.Telefono,

                Correo =
                    fila.Correo,

                EstadoID =
                    fila.EstadoID,

                Estado =
                    fila.Estado,

                TipoPagoID =
                    fila.TipoPagoID,

                TipoPago =
                    fila.TipoPago
            };

        cliente.Direcciones.Add(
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
            });

        return cliente;
    }

    private sealed class FilaBusquedaCliente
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

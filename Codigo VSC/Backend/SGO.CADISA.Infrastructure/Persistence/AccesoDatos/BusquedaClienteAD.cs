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

        if (string.IsNullOrWhiteSpace(termino))
        {
            return new ResultadoBusquedaClientes
            {
                Pagina = pagina,
                TamanoPagina = tamanoPagina,
                TotalRegistros = 0,
                TotalPaginas = 0,
                CoincidenciaExacta = false
            };
        }

        // PERSONAS FÍSICAS
        var personas = await (
            from cliente in dbContext.Clientes.AsNoTracking()

            join persona in dbContext.Personas.AsNoTracking()
                on cliente.Cedula equals persona.Cedula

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

            let nombreCompleto =
                persona.Nombre + " "
                + persona.Apellido1 + " "
                + persona.Apellido2

            let esExacta =
                persona.Cedula == termino
                || persona.NumeroTelefono == termino
                || correo.Email == termino

            where cliente.TipoClienteID == 1
                && (
                    esExacta
                    || nombreCompleto.Contains(termino)
                )

            select new FilaBusquedaCliente
            {
                ClienteID = cliente.ClienteID,

                TipoClienteID = cliente.TipoClienteID,

                TipoCliente = "Persona física",

                Identificacion = persona.Cedula,

                Nombre = nombreCompleto,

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
                    ?? string.Empty,

                EsExacta = esExacta
            }
        ).ToListAsync(cancellationToken);

        // PERSONAS JURÍDICAS
        var empresas = await (
            from cliente in dbContext.Clientes.AsNoTracking()

            join empresa in dbContext.Empresas.AsNoTracking()
                on cliente.EmpresaID equals (int?)empresa.EmpresaID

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

            let razonSocial =
                empresa.RazonSocial ?? string.Empty

            let esExacta =
                empresa.Cedula == termino
                || empresa.NumeroTelefono == termino
                || correo.Email == termino

            where cliente.TipoClienteID == 2
                && (
                    esExacta
                    || razonSocial.Contains(termino)
                )

            select new FilaBusquedaCliente
            {
                ClienteID = cliente.ClienteID,

                TipoClienteID = cliente.TipoClienteID,

                TipoCliente = "Persona jurídica",

                Identificacion =
                    empresa.Cedula ?? string.Empty,

                Nombre = razonSocial,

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
                    ?? string.Empty,

                EsExacta = esExacta
            }
        ).ToListAsync(cancellationToken);

        // UNIFICAR RESULTADOS

        var coincidencias =
            personas
                .Concat(empresas)
                .ToList();

        var hayCoincidenciaExacta =
            coincidencias.Any(c => c.EsExacta);

        // Si existe una coincidencia exacta,
        // se muestran únicamente las exactas.
        if (hayCoincidenciaExacta)
        {
            coincidencias =
                coincidencias
                    .Where(c => c.EsExacta)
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

        public bool EsExacta { get; set; }
    }
}
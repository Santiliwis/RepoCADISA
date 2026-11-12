using Microsoft.EntityFrameworkCore;
using SGO.CADISA.Application.InterfazAD;
using SGO.CADISA.Application.Objetos;

namespace SGO.CADISA.Infrastructure.Persistence.AccesoDatos;

public sealed class CrearOrdenServicioAD(
    CadisaDbContext dbContext) : ICrearOrdenServicioAD
{
    public async Task<ResultadoCrearOrdenServicio> CrearAsync(
        CrearOrdenServicioRequest request,
        CancellationToken cancellationToken = default)
    {
        // 1. VALIDAR CLIENTE

        var cliente = await dbContext.Clientes
            .AsNoTracking()
            .FirstOrDefaultAsync(
                c => c.ClienteID == request.ClienteID,
                cancellationToken);

        if (cliente is null)
        {
            return new ResultadoCrearOrdenServicio
            {
                Exitoso = false,
                Mensaje = "El cliente seleccionado no existe.",
                Errores = new Dictionary<string, string[]>
                {
                    ["clienteID"] =
                    [
                        "Seleccione un cliente válido."
                    ]
                }
            };
        }

        // RM-10-02: un cliente inactivo no recibe órdenes nuevas.
        var clienteActivo = await (
            from estado in dbContext.Estados.AsNoTracking()
            join categoria in dbContext.StateCategories.AsNoTracking()
                on estado.CategoriaEstadoID equals categoria.Id
            where estado.EstadoID == cliente.EstadoID
                  && categoria.Name == "Cliente"
                  && estado.NombreEstado == "Activo"
            select estado.EstadoID
        ).AnyAsync(cancellationToken);

        if (!clienteActivo)
        {
            return new ResultadoCrearOrdenServicio
            {
                Exitoso = false,
                Mensaje = "El cliente está inactivo y no puede recibir órdenes nuevas.",
                Errores = new Dictionary<string, string[]>
                {
                    ["clienteID"] =
                    [
                        "El cliente está inactivo. Un administrador puede reactivarlo en Clientes."
                    ]
                }
            };
        }

        // 2. VALIDAR DIRECCIÓN

        var direccionExiste = await dbContext.Direcciones
            .AsNoTracking()
            .AnyAsync(
                d => d.DireccionID == request.DireccionID,
                cancellationToken);

        if (!direccionExiste)
        {
            return new ResultadoCrearOrdenServicio
            {
                Exitoso = false,
                Mensaje = "La dirección seleccionada no existe.",
                Errores = new Dictionary<string, string[]>
                {
                    ["direccionID"] =
                    [
                        "Seleccione una dirección válida."
                    ]
                }
            };
        }

        // En la estructura actual de CADISA cada cliente
        // posee su DireccionID.
        if (!cliente.DireccionID.HasValue ||
            cliente.DireccionID.Value != request.DireccionID)
        {
            return new ResultadoCrearOrdenServicio
            {
                Exitoso = false,
                Mensaje =
                    "La dirección seleccionada no corresponde al cliente.",
                Errores = new Dictionary<string, string[]>
                {
                    ["direccionID"] =
                    [
                        "La dirección no pertenece al cliente seleccionado."
                    ]
                }
            };
        }

        // 3. OBTENER ESTADO PENDIENTE DE ÓRDENES

        var estadoPendienteId = await (
            from estado in dbContext.Estados.AsNoTracking()
            join categoria in dbContext.StateCategories.AsNoTracking()
                on estado.CategoriaEstadoID equals categoria.Id
            where categoria.Name == "Ordenes"
                  && estado.NombreEstado == "Pendiente"
            select (int?)estado.EstadoID
        ).FirstOrDefaultAsync(cancellationToken);

        if (!estadoPendienteId.HasValue)
        {
            return new ResultadoCrearOrdenServicio
            {
                Exitoso = false,
                Mensaje =
                    "No se encontró el estado Pendiente para Órdenes."
            };
        }

        // 4. OBTENER ESTADO ACTIVO DE SERVICIOS

        var estadoActivoServicioId = await (
            from estado in dbContext.Estados.AsNoTracking()
            join categoria in dbContext.StateCategories.AsNoTracking()
                on estado.CategoriaEstadoID equals categoria.Id
            where categoria.Name == "Servicios"
                  && estado.NombreEstado == "Activo"
            select (int?)estado.EstadoID
        ).FirstOrDefaultAsync(cancellationToken);

        if (!estadoActivoServicioId.HasValue)
        {
            return new ResultadoCrearOrdenServicio
            {
                Exitoso = false,
                Mensaje =
                    "No se encontró el estado Activo para Servicios."
            };
        }

        // 5. VALIDAR SERVICIOS Y CALCULAR MONTO

        decimal montoEstimado = 0;

        var detalles = new List<OrdenUnitaria>();

        foreach (var detalleRequest in request.Servicios)
        {
            var servicio = await dbContext.Servicios
                .AsNoTracking()
                .FirstOrDefaultAsync(
                    s => s.ServicioID ==
                         detalleRequest.ServicioID,
                    cancellationToken);

            if (servicio is null)
            {
                return new ResultadoCrearOrdenServicio
                {
                    Exitoso = false,
                    Mensaje =
                        $"El servicio {detalleRequest.ServicioID} no existe.",
                    Errores = new Dictionary<string, string[]>
                    {
                        ["servicios"] =
                        [
                            "Uno de los servicios seleccionados no existe."
                        ]
                    }
                };
            }

            if (servicio.EstadoID !=
                estadoActivoServicioId.Value)
            {
                return new ResultadoCrearOrdenServicio
                {
                    Exitoso = false,
                    Mensaje =
                        $"El servicio {servicio.Nombre} no está activo.",
                    Errores = new Dictionary<string, string[]>
                    {
                        ["servicios"] =
                        [
                            $"El servicio {servicio.Nombre} no está activo."
                        ]
                    }
                };
            }

            var subtotal =
                detalleRequest.Cantidad *
                servicio.PrecioBase;

            var montoImpuesto =
                subtotal *
                (servicio.Impuesto / 100m);

            montoEstimado +=
                subtotal + montoImpuesto;

            detalles.Add(
                new OrdenUnitaria
                {
                    ServicioID =
                        servicio.ServicioID,

                    Fecha =
                        request.FechaServicio.Date,

                    PrecioUnitarioAplicado =
                        servicio.PrecioBase,

                    ImpuestoAplicado =
                        servicio.Impuesto,

                    Cantidad =
                        detalleRequest.Cantidad
                });
        }

        // 6. INICIAR TRANSACCIÓN

        await using var transaccion =
            await dbContext.Database.BeginTransactionAsync(
                cancellationToken);

        try
        {

            // 7. CREAR CABECERA

            var orden = new OrdenCompleta
            {
                EstadoID =
                    estadoPendienteId.Value,

                Fecha =
                    request.FechaServicio.Date,

                HoraInicio =
                    request.HoraInicio,

                Descripcion =
                    request.Observaciones,

                ClienteID =
                    request.ClienteID,

                EmpresaID =
                    cliente.EmpresaID,

                DireccionID =
                    request.DireccionID,

                Prioridad =
                    request.Prioridad,

                MontoEstimado =
                    montoEstimado
            };

            dbContext.OrdenesCompletas.Add(orden);

            await dbContext.SaveChangesAsync(
                cancellationToken);

            // 8. GENERAR NÚMERO ÚNICO

            orden.NumeroOrden =
                $"ORD-{orden.OrdenCompletaID:000000}";

            await dbContext.SaveChangesAsync(
                cancellationToken);

            // 9. GUARDAR SERVICIOS

            dbContext.OrdenesUnitarias.AddRange(
                detalles);

            await dbContext.SaveChangesAsync(
                cancellationToken);

            // 10. RELACIONAR SERVICIOS CON LA ORDEN

            foreach (var detalle in detalles)
            {
                dbContext.OrdenesMedias.Add(
                    new OrdenMedia
                    {
                        OrdenCompletaID =
                            orden.OrdenCompletaID,

                        OrdenUnitariaID =
                            detalle.OrdenUnitariaID
                    });
            }

            await dbContext.SaveChangesAsync(
                cancellationToken);

            // 11. CONFIRMAR TRANSACCIÓN

            await transaccion.CommitAsync(
                cancellationToken);

            // 12. RESULTADO

            return new ResultadoCrearOrdenServicio
            {
                Exitoso = true,

                OrdenCompletaID =
                    orden.OrdenCompletaID,

                NumeroOrden =
                    orden.NumeroOrden,

                MontoEstimado =
                    orden.MontoEstimado,

                Estado =
                    "Pendiente",

                Mensaje =
                    "La orden de servicio fue creada correctamente."
            };
        }
        catch
        {
            await transaccion.RollbackAsync(
                cancellationToken);

            throw;
        }
    }
}
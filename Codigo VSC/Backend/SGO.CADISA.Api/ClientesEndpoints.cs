using SGO.CADISA.Api.Contracts;
using SGO.CADISA.Application.InterfazAD;
using SGO.CADISA.Application.Objetos;

namespace SGO.CADISA.Api;

public static class ClientesEndpoints
{
    public static IEndpointRouteBuilder MapClientesEndpoints(
        this IEndpointRouteBuilder app)
    {
        app.MapPost("/api/clientes", async (
            RegistrarClienteRequest request,
            IRegistroClienteAD registroClienteAD,
            CancellationToken cancellationToken) =>
        {
            var identificacion = request.Cedula.Trim();

            if (request.TipoClienteID is not 1 and not 2)
            {
                return Results.BadRequest(new
                {
                    mensaje = "El tipo de cliente no es válido."
                });
            }

            if (string.IsNullOrWhiteSpace(identificacion))
            {
                return Results.BadRequest(new
                {
                    mensaje = "La identificación es obligatoria."
                });
            }

            if (string.IsNullOrWhiteSpace(request.Telefono))
            {
                return Results.BadRequest(new
                {
                    mensaje = "El teléfono es obligatorio."
                });
            }

            if (string.IsNullOrWhiteSpace(request.Correo))
            {
                return Results.BadRequest(new
                {
                    mensaje = "El correo electrónico es obligatorio."
                });
            }

            if (request.DistritoID <= 0)
            {
                return Results.BadRequest(new
                {
                    mensaje = "Debe seleccionar un distrito."
                });
            }

            if (request.TipoPagoID <= 0)
            {
                return Results.BadRequest(new
                {
                    mensaje =
                        "Debe seleccionar una condición de pago."
                });
            }

            var existe =
                await registroClienteAD
                    .ExisteClientePorIdentificacionAsync(
                        identificacion,
                        request.TipoClienteID,
                        cancellationToken);

            if (existe)
            {
                return Results.Conflict(new
                {
                    mensaje =
                        "Ya existe un cliente con esta identificación."
                });
            }

            var telefono = new Telefono
            {
                Numero = request.Telefono.Trim(),
                TipoNumero = "Principal"
            };

            var correo = new Correo
            {
                Email = request.Correo.Trim(),
                TipoCorreo = "Principal"
            };

            var direccion = new Direccion
            {
                DistritoID = request.DistritoID,
                DireccionExacta =
                    request.DireccionExacta.Trim()
            };

            var cliente = new Cliente
            {
                TipoClienteID = request.TipoClienteID,
                EstadoID = request.EstadoID ?? 1,
                TipoPagoID = request.TipoPagoID
            };

            int clienteId;

            if (request.TipoClienteID == 1)
            {
                if (
                    string.IsNullOrWhiteSpace(request.Nombre) ||
                    string.IsNullOrWhiteSpace(request.Apellido1)
                )
                {
                    return Results.BadRequest(new
                    {
                        mensaje =
                            "El nombre y el primer apellido son obligatorios."
                    });
                }

                var persona = new Persona
                {
                    Cedula = identificacion,
                    Nombre = request.Nombre.Trim(),
                    Apellido1 = request.Apellido1.Trim(),
                    Apellido2 = request.Apellido2.Trim(),
                    EstadoID = request.EstadoID ?? 1
                };

                clienteId =
                    await registroClienteAD
                        .RegistrarPersonaFisicaAsync(
                            persona,
                            telefono,
                            correo,
                            direccion,
                            cliente,
                            cancellationToken);
            }
            else
            {
                if (string.IsNullOrWhiteSpace(
                    request.RazonSocial))
                {
                    return Results.BadRequest(new
                    {
                        mensaje =
                            "La razón social es obligatoria."
                    });
                }

                var empresa = new Empresa
                {
                    Cedula = identificacion,
                    RazonSocial =
                        request.RazonSocial.Trim(),
                    TipoClienteID =
                        request.TipoClienteID,
                    EstadoID =
                        request.EstadoID ?? 1
                };

                clienteId =
                    await registroClienteAD
                        .RegistrarPersonaJuridicaAsync(
                            empresa,
                            telefono,
                            correo,
                            direccion,
                            cliente,
                            cancellationToken);
            }

            return Results.Created(
                $"/api/clientes/{clienteId}",
                new
                {
                    clienteId,
                    mensaje =
                        "Cliente registrado correctamente."
                });
        });

        return app;
    }
}
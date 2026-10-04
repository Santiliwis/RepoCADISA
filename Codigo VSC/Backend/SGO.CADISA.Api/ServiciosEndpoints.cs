using Microsoft.AspNetCore.Antiforgery;
using SGO.CADISA.Api.Authorization;
using SGO.CADISA.Application.InterfazAD;
using SGO.CADISA.Application.LogicaNegocio.Servicios;
using SGO.CADISA.Application.Objetos;

namespace SGO.CADISA.Api;

public static class ServiciosEndpoints
{
    public static IEndpointRouteBuilder MapServiciosEndpoints(
        this IEndpointRouteBuilder app)
    {
        app.MapGet(
            "/api/servicios/categorias",
            async (
                IRegistroServicioAD registroServicioAD,
                CancellationToken cancellationToken) =>
            {
                var categorias =
                    await registroServicioAD
                        .ObtenerCategoriasAsync(
                            cancellationToken);

                return Results.Ok(categorias);
            })
            .RequireAuthorization(
                CadisaPolicies.ServiceManagement);

        app.MapPost(
            "/api/servicios",
            async (
                RegistrarServicioRequest request,
                RegistroServicioLogica registroServicioLogica,
                HttpContext http,
                IAntiforgery antiforgery,
                CancellationToken cancellationToken) =>
            {
                try
                {
                    await antiforgery
                        .ValidateRequestAsync(http);
                }
                catch (AntiforgeryValidationException)
                {
                    return Results.BadRequest(
                        new
                        {
                            mensaje =
                                "La solicitud no es válida."
                        });
                }

                var resultado =
                    await registroServicioLogica
                        .RegistrarAsync(
                            request,
                            cancellationToken);

                if (resultado.EsConflicto)
                {
                    return Results.Conflict(
                        new
                        {
                            mensaje =
                                resultado.Mensaje,

                            errores =
                                resultado.Errores
                        });
                }

                if (!resultado.EsExitoso)
                {
                    return Results.BadRequest(
                        new
                        {
                            mensaje =
                                resultado.Mensaje,

                            errores =
                                resultado.Errores
                        });
                }

                return Results.Created(
                    $"/api/servicios/{resultado.ServicioId}",
                    new
                    {
                        servicioId =
                            resultado.ServicioId,

                        mensaje =
                            resultado.Mensaje
                    });
            })
            .RequireAuthorization(
                CadisaPolicies.ServiceManagement);

        return app;
    }
}
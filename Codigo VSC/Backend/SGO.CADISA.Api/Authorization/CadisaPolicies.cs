using Microsoft.AspNetCore.Authorization;

namespace SGO.CADISA.Api.Authorization;

public static class CadisaPolicies
{
    public const string AdministratorOnly =
        "Cadisa.AdministratorOnly";

    public const string ClientManagement =
        "Cadisa.ClientManagement";

    public const string ServiceManagement =
        "Cadisa.ServiceManagement";

    public const string OrderRead =
        "Cadisa.OrderRead";

    public const string OrderManagement =
        "Cadisa.OrderManagement";

    public const string TechnicianOnly =
        "Cadisa.TechnicianOnly";

    public const string BillingManagement =
        "Cadisa.BillingManagement";

    public const string ReportsManagement =
        "Cadisa.ReportsManagement";

    public static IServiceCollection AddCadisaAuthorization(
        this IServiceCollection services)
    {
        services.AddAuthorizationBuilder()
            .SetFallbackPolicy(
                new AuthorizationPolicyBuilder()
                    .RequireAuthenticatedUser()
                    .Build())
            .AddPolicy(AdministratorOnly, policy =>
                policy.RequireRole(CadisaRoles.Administrador))
            .AddPolicy(ClientManagement, policy =>
                policy.RequireRole(
                    CadisaRoles.Administrador,
                    CadisaRoles.Operaciones))
            .AddPolicy(ServiceManagement, policy =>
                policy.RequireRole(
                    CadisaRoles.Administrador,
                    CadisaRoles.Operaciones))
            .AddPolicy(TechnicianOnly, policy =>
                policy.RequireRole(CadisaRoles.Tecnico))
            .AddPolicy(BillingManagement, policy =>
                policy.RequireRole(
                    CadisaRoles.Administrador,
                    CadisaRoles.Facturacion))
            .AddPolicy(OrderRead, policy =>
                policy.RequireRole(
                    CadisaRoles.Administrador,
                    CadisaRoles.Operaciones,
                    CadisaRoles.Tecnico))
            .AddPolicy(OrderManagement, policy =>
                policy.RequireRole(
                    CadisaRoles.Administrador,
                    CadisaRoles.Operaciones))
            .AddPolicy(ReportsManagement, policy =>
                policy.RequireRole(
                    CadisaRoles.Administrador,
                    CadisaRoles.Gerente));

        return services;
    }
}

using Microsoft.AspNetCore.Authorization;

namespace SGO.CADISA.Api.Authorization;

public static class CadisaPolicies
{
    public const string AdministratorOnly = "Cadisa.AdministratorOnly";
    public const string ClientManagement  = "Cadisa.ClientManagement";
    public const string ServiceManagement = "Cadisa.ServiceManagement";

    public static IServiceCollection AddCadisaAuthorization(this IServiceCollection services)
    {
        services.AddAuthorizationBuilder()
            .SetFallbackPolicy(new AuthorizationPolicyBuilder()
                .RequireAuthenticatedUser()
                .Build())
            .AddPolicy(AdministratorOnly, policy =>
                policy.RequireRole(CadisaRoles.Administrador))
            .AddPolicy(ClientManagement, policy =>
                policy.RequireRole(CadisaRoles.Administrador, CadisaRoles.Operaciones))
            .AddPolicy(ServiceManagement, policy =>
                policy.RequireRole(CadisaRoles.Administrador, CadisaRoles.Operaciones));

        return services;
    }
}

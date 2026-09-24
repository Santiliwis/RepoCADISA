using System.Text.Json;
using System.Text.Json.Serialization;
using Microsoft.AspNetCore.Diagnostics.HealthChecks;
using Microsoft.Extensions.Diagnostics.HealthChecks;
using SGO.CADISA.Api;
using SGO.CADISA.Application.InterfazLN;
using SGO.CADISA.Application.LogicaNegocio.UserModule;
using SGO.CADISA.Application.SystemStatus;
using SGO.CADISA.Infrastructure;
using SGO.CADISA.Application.Logicas;

var builder = WebApplication.CreateBuilder(args);

builder.Services.AddScoped<RegistroClienteLogica>();
builder.Services.AddScoped<BusquedaClienteLogica>();
builder.Logging.ClearProviders();
builder.Logging.AddConsole();
builder.Services.AddProblemDetails();
builder.Services.AddOpenApi();
builder.Services.AddAuthorization();
builder.Services.ConfigureHttpJsonOptions(options =>
    options.SerializerOptions.Converters.Add(new JsonStringEnumConverter(JsonNamingPolicy.CamelCase)));
builder.Services.AddScoped<ISystemStatusService, SystemStatusService>();
builder.Services.AddScoped<IUsuarioLN, ComprobarUsuario>();
builder.Services.AddScoped<CambiarContraseña>();
builder.Services.AddInfrastructure(builder.Configuration);
builder.Services.AddHealthChecks()
    .AddCheck<CadisaDatabaseHealthCheck>("database", tags: ["ready"]);

var frontendOrigin = builder.Configuration["Frontend:Origin"] ?? "http://localhost:5173";
builder.Services.AddCors(options =>
{
    options.AddPolicy("Frontend", policy =>
        policy.WithOrigins(frontendOrigin)
            .AllowAnyHeader()
            .AllowAnyMethod());
});

var app = builder.Build();

app.UseExceptionHandler();
app.UseHttpsRedirection();
app.UseCors("Frontend");
app.UseAuthorization();

if (app.Environment.IsDevelopment())
{
    app.MapOpenApi();
}

app.MapHealthChecks("/health/live", new HealthCheckOptions
{
    Predicate = _ => false
});
app.MapHealthChecks("/health/ready", new HealthCheckOptions
{
    Predicate = registration => registration.Tags.Contains("ready")
});
app.MapSystemEndpoints();
app.MapClientesEndpoints();
app.MapCatalogosEndpoints();
app.MapUsuarioEndpoints();

app.Run();

public partial class Program;

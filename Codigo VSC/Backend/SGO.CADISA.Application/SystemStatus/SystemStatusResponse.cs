namespace SGO.CADISA.Application.SystemStatus;

public sealed record SystemStatusResponse(
    ServiceAvailability Api,
    ServiceAvailability Database,
    DateTimeOffset CheckedAtUtc);

using SGO.CADISA.Application.Objetos;

namespace SGO.CADISA.Infrastructure.Persistence;

public sealed class SecurityUser
{
    public int Id { get; set; }
    public required string Name { get; set; }
    public required string Email { get; set; }
    public string NormalizedEmail { get; private set; } = string.Empty;
    public string? PasswordHash { get; set; }
    public int StateId { get; set; }
    public Estado State { get; set; } = null!;
    public int? EmployeeId { get; set; }
    public int RoleId { get; set; }
    public SecurityRole Role { get; set; } = null!;
}

public sealed class SecurityRole
{
    public int Id { get; set; }
    public required string Name { get; set; }
}

public sealed class StateCategory
{
    public int Id { get; set; }
    public required string Name { get; set; }
}

public sealed class UserActivation
{
    public int Id { get; set; }
    public int UserId { get; set; }
    public required string TokenHash { get; set; }
    public DateTime ExpiresAtUtc { get; set; }
    public DateTime? UsedAtUtc { get; set; }
}

public sealed class SecurityAudit
{
    public long Id { get; set; }
    public int? UserId { get; set; }
    public string? AttemptedEmail { get; set; }
    public int? ActorUserId { get; set; }
    public required string Event { get; set; }
    public string? Detail { get; set; }
    public DateTime AtUtc { get; set; } = DateTime.UtcNow;
}

public sealed class PasswordReset
{
    public int Id { get; set; }
    public int UserId { get; set; }
    public required string TokenHash { get; set; }
    public DateTime ExpiresAtUtc { get; set; }
    public DateTime? UsedAtUtc { get; set; }
}

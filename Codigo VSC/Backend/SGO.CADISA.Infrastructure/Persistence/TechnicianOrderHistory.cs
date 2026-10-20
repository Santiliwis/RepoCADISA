using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace SGO.CADISA.Infrastructure.Persistence;

// Esta clase representa la tabla donde guardamos cada cambio de técnico
// en una orden (asignación o reasignación).
[Table("TechnicianOrderHistory", Schema = "dbo")]
public sealed class TechnicianOrderHistory
{
    [Key]
    public int Id { get; set; }

    // A qué orden pertenece este cambio
    public int OrderId { get; set; }

    // Técnico anterior (queda vacío si es la primera asignación)
    public int? PreviousEmployeeId { get; set; }

    // Técnico nuevo
    public int NewEmployeeId { get; set; }

    // Motivo (solo se llena en reasignaciones)
    [MaxLength(500)]
    public string? Reason { get; set; }

    // Qué usuario hizo el cambio
    public int UserId { get; set; }

    // Cuándo se hizo
    public DateTime ChangedAtUtc { get; set; } = DateTime.UtcNow;
}

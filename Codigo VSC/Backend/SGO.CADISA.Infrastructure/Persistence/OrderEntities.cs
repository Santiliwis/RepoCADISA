namespace SGO.CADISA.Infrastructure.Persistence;

public sealed class TechnicianOrder
{
    public int Id { get; set; }
    public int OrderId { get; set; }
    public int EmployeeId { get; set; }
}

public sealed class TecnicoEspecialidad
{
    public int EmpleadoId { get; set; }
    public int CategoriaServicioId { get; set; }
}

public sealed class OrderStatusHistory
{
    public int Id { get; set; }
    public int OrderId { get; set; }
    public int? PreviousStatusId { get; set; }
    public int NewStatusId { get; set; }
    public string? Reason { get; set; }
    public int UserId { get; set; }
    public DateTime ChangedAtUtc { get; set; }
}

public sealed class CustomerAddressLink
{
    public int AddressId { get; set; }
    public int CustomerId { get; set; }
    public int CompanyId { get; set; }
}

using Microsoft.EntityFrameworkCore;
using SGO.CADISA.Application.Objetos;

namespace SGO.CADISA.Infrastructure.Persistence;

public sealed class CadisaDbContext(DbContextOptions<CadisaDbContext> options) : DbContext(options)
{
    public DbSet<Servicio> Servicios => Set<Servicio>();
    public DbSet<CategoriaServicio> CategoriasServicio => Set<CategoriaServicio>();
    public DbSet<Empleado> Empleados => Set<Empleado>();
    public DbSet<Persona> Personas => Set<Persona>();
    public DbSet<Estado> Estados => Set<Estado>();
    public DbSet<Correo> Correos => Set<Correo>();
    public DbSet<Telefono> Telefonos => Set<Telefono>();
    public DbSet<Cliente> Clientes => Set<Cliente>();
    public DbSet<Provincia> Provincias => Set<Provincia>();
    public DbSet<Canton> Cantones => Set<Canton>();
    public DbSet<Distrito> Distritos => Set<Distrito>();
    public DbSet<TipoPago> TiposPago => Set<TipoPago>();
    public DbSet<Empresa> Empresas => Set<Empresa>();
    public DbSet<Direccion> Direcciones => Set<Direccion>();

    public DbSet<SecurityUser> Users => Set<SecurityUser>();
    public DbSet<SecurityRole> Roles => Set<SecurityRole>();
    public DbSet<StateCategory> StateCategories => Set<StateCategory>();
    public DbSet<UserActivation> Activations => Set<UserActivation>();
    public DbSet<SecurityAudit> SecurityAudits => Set<SecurityAudit>();
    public DbSet<PasswordReset> PasswordResets => Set<PasswordReset>();
    public DbSet<OrdenCompleta> OrdenesCompletas => Set<OrdenCompleta>();
    public DbSet<OrdenUnitaria> OrdenesUnitarias => Set<OrdenUnitaria>();
    public DbSet<OrdenMedia> OrdenesMedias => Set<OrdenMedia>();
    public DbSet<TechnicianOrder> TechnicianOrders => Set<TechnicianOrder>();
    public DbSet<TecnicoEspecialidad> TechnicianSpecialties => Set<TecnicoEspecialidad>();
    public DbSet<OrderStatusHistory> OrderStatusHistory => Set<OrderStatusHistory>();
    public DbSet<CustomerAddressLink> CustomerAddressLinks => Set<CustomerAddressLink>();

    public DbSet<TechnicianOrderHistory> TechnicianOrderHistory => Set<TechnicianOrderHistory>();

    // RM-03-03: observaciones y fotografías de órdenes.
    public DbSet<ObservacionOrden> OrderObservations => Set<ObservacionOrden>();
    public DbSet<FotoObservacionOrden> ObservationPhotos => Set<FotoObservacionOrden>();

    public DbSet<Factura> Facturas => Set<Factura>();
    public DbSet<FacturaDetalle> FacturaDetalles => Set<FacturaDetalle>();

    public DbSet<Pago> Pagos => Set<Pago>();

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        modelBuilder.Entity<SecurityUser>(entity =>
        {
            entity.ToTable("Usuario");
            entity.HasKey(user => user.Id);
            entity.Property(user => user.Id).HasColumnName("UsuarioID");
            entity.Property(user => user.Name).HasColumnName("Nombre");
            entity.Property(user => user.Email).HasColumnName("Correo");
            entity.Property(user => user.NormalizedEmail).HasColumnName("CorreoNormalizado")
                .HasComputedColumnSql("UPPER(LTRIM(RTRIM([Correo])))", stored: true);
            entity.Property(user => user.PasswordHash).HasColumnName("PasswordHash");
            entity.Property(user => user.StateId).HasColumnName("EstadoID");
            entity.Property(user => user.EmployeeId).HasColumnName("EmpleadoID");
            entity.Property(user => user.RoleId).HasColumnName("RolID");
            entity.HasOne(user => user.Role).WithMany().HasForeignKey(user => user.RoleId);
            entity.HasOne(user => user.State).WithMany().HasForeignKey(user => user.StateId);
            entity.HasIndex(user => user.NormalizedEmail).IsUnique();
        });
        modelBuilder.Entity<SecurityRole>(entity =>
        {
            entity.ToTable("Roles");
            entity.HasKey(role => role.Id);
            entity.Property(role => role.Id).HasColumnName("RolID");
            entity.Property(role => role.Name).HasColumnName("Descripcion");
        });
        modelBuilder.Entity<StateCategory>(entity =>
        {
            entity.ToTable("CategoriaEstado");
            entity.HasKey(category => category.Id);
            entity.Property(category => category.Id).HasColumnName("CategoriaEstadoID");
            entity.Property(category => category.Name).HasColumnName("Nombre");
        });
        modelBuilder.Entity<UserActivation>(entity =>
        {
            entity.ToTable("ActivacionUsuario");
            entity.HasKey(activation => activation.Id);
            entity.Property(activation => activation.Id).HasColumnName("ActivacionUsuarioID");
            entity.Property(activation => activation.UserId).HasColumnName("UsuarioID");
            entity.Property(activation => activation.TokenHash).HasColumnName("TokenHash");
            entity.Property(activation => activation.ExpiresAtUtc).HasColumnName("ExpiraUtc");
            entity.Property(activation => activation.UsedAtUtc).HasColumnName("UsadoUtc");
            entity.HasIndex(activation => activation.TokenHash).IsUnique();
        });
        modelBuilder.Entity<SecurityAudit>(entity =>
        {
            entity.ToTable("BitacoraSeguridad");
            entity.HasKey(audit => audit.Id);
            entity.Property(audit => audit.Id).HasColumnName("BitacoraSeguridadID");
            entity.Property(audit => audit.UserId).HasColumnName("UsuarioID");
            entity.Property(audit => audit.AttemptedEmail).HasColumnName("CorreoIntentado");
            entity.Property(audit => audit.ActorUserId).HasColumnName("ActorUsuarioID");
            entity.Property(audit => audit.Event).HasColumnName("Evento");
            entity.Property(audit => audit.Detail).HasColumnName("Detalle");
            entity.Property(audit => audit.AtUtc).HasColumnName("FechaUtc");
        });
        modelBuilder.Entity<PasswordReset>(entity =>
        {
            entity.ToTable("RecuperacionContrasena");
            entity.HasKey(reset => reset.Id);
            entity.Property(reset => reset.Id).HasColumnName("RecuperacionContrasenaID");
            entity.Property(reset => reset.UserId).HasColumnName("UsuarioID");
            entity.Property(reset => reset.TokenHash).HasColumnName("TokenHash");
            entity.Property(reset => reset.ExpiresAtUtc).HasColumnName("ExpiraUtc");
            entity.Property(reset => reset.UsedAtUtc).HasColumnName("UsadoUtc");
            entity.HasIndex(reset => reset.TokenHash).IsUnique();
        });
        modelBuilder.Entity<Servicio>(entity =>
{
    entity.Property(servicio => servicio.PrecioBase).HasPrecision(18, 2);
    entity.Property(servicio => servicio.Impuesto).HasPrecision(5, 2);
});
        modelBuilder.Entity<OrdenCompleta>(entity =>
{
    entity.Property(o => o.MontoEstimado)
        .HasPrecision(18, 2);
});

        modelBuilder.Entity<OrdenUnitaria>(entity =>
        {
            entity.ToTable("OrdenUnitaria", table => table.UseSqlOutputClause(false));

            entity.Property(o => o.PrecioUnitarioAplicado)
                .HasPrecision(18, 2);

            entity.Property(o => o.ImpuestoAplicado)
                .HasPrecision(5, 2);

            entity.Property(o => o.Cantidad)
                .HasPrecision(18, 2);
        });

        modelBuilder.Entity<OrdenMedia>(entity =>
        {
            entity.HasKey(o => new
            {
                o.OrdenUnitariaID,
                o.OrdenCompletaID
            });
        });

        modelBuilder.Entity<Empleado>(entity =>
        {
            entity.ToTable("Empleado");
            // Igual que la columna DECIMAL(12,2) de Codigo BD/1-Esquema/CrearBaseDatos.sql.
            entity.Property(empleado => empleado.Salario).HasPrecision(12, 2);
        });

        modelBuilder.Entity<TechnicianOrder>(entity =>
        {
            entity.ToTable("TecnicoOrden");
            entity.HasKey(order => order.Id);
            entity.Property(order => order.Id).HasColumnName("TecnicoOrdenID");
            entity.Property(order => order.OrderId).HasColumnName("OrdenCompletaID");
            entity.Property(order => order.EmployeeId).HasColumnName("EmpleadoID");
        });

        modelBuilder.Entity<TecnicoEspecialidad>(entity =>
        {
            entity.ToTable("TecnicoEspecialidad");
            entity.HasKey(specialty => new
            {
                specialty.EmpleadoId,
                specialty.CategoriaServicioId
            });
            entity.Property(specialty => specialty.EmpleadoId).HasColumnName("EmpleadoID");
            entity.Property(specialty => specialty.CategoriaServicioId)
                .HasColumnName("CategoriaServicioID");
        });

        modelBuilder.Entity<OrderStatusHistory>(entity =>
        {
            entity.ToTable("HistorialOrdenEstado");
            entity.HasKey(history => history.Id);
            entity.Property(history => history.Id).HasColumnName("HistorialOrdenEstadoID");
            entity.Property(history => history.OrderId).HasColumnName("OrdenCompletaID");
            entity.Property(history => history.PreviousStatusId).HasColumnName("EstadoAnteriorID");
            entity.Property(history => history.NewStatusId).HasColumnName("EstadoNuevoID");
            entity.Property(history => history.Reason).HasColumnName("Motivo");
            entity.Property(history => history.UserId).HasColumnName("UsuarioID");
            entity.Property(history => history.ChangedAtUtc).HasColumnName("FechaCambioUtc");
        });

        modelBuilder.Entity<CustomerAddressLink>(entity =>
        {
            entity.ToTable("DireccionCliente");
            entity.HasKey(link => new
            {
                link.AddressId,
                link.CustomerId,
                link.CompanyId
            });
            entity.Property(link => link.AddressId).HasColumnName("DireccionID");
            entity.Property(link => link.CustomerId).HasColumnName("ClienteID");
            entity.Property(link => link.CompanyId).HasColumnName("EmpresaID");
        });

        modelBuilder.Entity<TechnicianOrderHistory>(entity =>
        {
            entity.ToTable("HistorialTecnicoOrden");
            entity.HasKey(history => history.Id);
            entity.Property(history => history.Id).HasColumnName("HistorialTecnicoOrdenID");
            entity.Property(history => history.OrderId).HasColumnName("OrdenCompletaID");
            entity.Property(history => history.PreviousEmployeeId).HasColumnName("EmpleadoAnteriorID");
            entity.Property(history => history.NewEmployeeId).HasColumnName("EmpleadoNuevoID");
            entity.Property(history => history.Reason).HasColumnName("Motivo");
            entity.Property(history => history.UserId).HasColumnName("UsuarioID");
            entity.Property(history => history.ChangedAtUtc).HasColumnName("FechaCambioUtc");
        });

        // RM-03-03: observaciones del servicio.
        modelBuilder.Entity<ObservacionOrden>(entity =>
        {
            entity.ToTable("ObservacionOrden");
            entity.HasKey(o => o.Id);
            entity.Property(o => o.Id).HasColumnName("ObservacionOrdenID");
            entity.Property(o => o.OrdenCompletaId).HasColumnName("OrdenCompletaID");
            entity.Property(o => o.EmpleadoId).HasColumnName("EmpleadoID");
            entity.Property(o => o.UsuarioId).HasColumnName("UsuarioID");
            entity.Property(o => o.Texto).HasMaxLength(3000).IsRequired();
            entity.Property(o => o.FechaObservacion).HasColumnType("date");
            entity.Property(o => o.FechaRegistroUtc).HasColumnType("datetime2(7)")
                .HasDefaultValueSql("SYSUTCDATETIME()");

            entity.HasMany(o => o.Fotos)
                .WithOne()
                .HasForeignKey(f => f.ObservacionOrdenId)
                .OnDelete(DeleteBehavior.NoAction);
        });

        // RM-03-03: fotografías privadas almacenadas en SQL Server.
        modelBuilder.Entity<FotoObservacionOrden>(entity =>
        {
            entity.ToTable("FotoObservacionOrden");
            entity.HasKey(f => f.Id);
            entity.Property(f => f.Id).HasColumnName("FotoObservacionOrdenID");
            entity.Property(f => f.ObservacionOrdenId).HasColumnName("ObservacionOrdenID");
            entity.Property(f => f.NombreArchivo).HasMaxLength(255).IsRequired();
            entity.Property(f => f.TipoContenido).HasMaxLength(30)
                .IsUnicode(false).IsRequired();
            entity.Property(f => f.Contenido).HasColumnType("varbinary(max)").IsRequired();
        });

        modelBuilder.Entity<Factura>(entity =>
        {
            entity.ToTable("Facturas");
            entity.HasKey(f => f.FacturaID);
            entity.Property(f => f.NumeroFactura).HasMaxLength(50).IsRequired();
            entity.Property(f => f.Estado).HasMaxLength(20).IsRequired();
            entity.Property(f => f.Subtotal).HasPrecision(18, 2);
            entity.Property(f => f.Impuestos).HasPrecision(18, 2);
            entity.Property(f => f.Total).HasPrecision(18, 2);

            entity.Property(f => f.SaldoPendiente).HasPrecision(18, 2);

            entity.HasMany(f => f.Detalles)
                  .WithOne(d => d.Factura)
                  .HasForeignKey(d => d.FacturaID)
                  .OnDelete(DeleteBehavior.Cascade);
        });

        modelBuilder.Entity<FacturaDetalle>(entity =>
        {
            entity.ToTable("FacturaDetalles");
            entity.HasKey(d => d.FacturaDetalleID);
            entity.Property(d => d.Descripcion).HasMaxLength(255).IsRequired();
            entity.Property(d => d.Cantidad).HasPrecision(18, 2);
            entity.Property(d => d.PrecioUnitario).HasPrecision(18, 2);
            entity.Property(d => d.SubtotalLinea).HasPrecision(18, 2);
        });

        // 👇 CONFIGURACIÓN DE LA NUEVA TABLA PAGOS 👇
        modelBuilder.Entity<Pago>(entity =>
        {
            entity.ToTable("Pagos");
            entity.HasKey(p => p.PagoID);
            entity.Property(p => p.Monto).HasPrecision(18, 2);
            entity.Property(p => p.MedioPago).HasMaxLength(50).IsRequired();
            entity.Property(p => p.Referencia).HasMaxLength(100).IsRequired();
        });

    }
}

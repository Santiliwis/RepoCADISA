using Microsoft.EntityFrameworkCore;
using SGO.CADISA.Application.InterfazAD;
using SGO.CADISA.Application.Objetos;

namespace SGO.CADISA.Infrastructure.Persistence.AccesoDatos;

// RM-10-01: prevalidación sin tocar la base e importación en una sola transacción.
public sealed class ImportacionClientesAD(CadisaDbContext db) : IImportacionClientesAD
{
    public async Task<ResultadoImportacionClientes> ValidarAsync(
        string nombreArchivo,
        byte[] contenido,
        CancellationToken cancellationToken)
    {
        var catalogos = await CargarCatalogosAsync(cancellationToken);
        return ReglasImportacionClientes.Evaluar(nombreArchivo, contenido, catalogos).Resultado;
    }

    public async Task<ResultadoImportacionClientes> ImportarAsync(
        string nombreArchivo,
        byte[] contenido,
        int actorUsuarioId,
        string nombreUsuario,
        CancellationToken cancellationToken)
    {
        var catalogos = await CargarCatalogosAsync(cancellationToken);
        var evaluacion = ReglasImportacionClientes.Evaluar(nombreArchivo, contenido, catalogos);

        if (evaluacion.Resultado.TieneErroresCriticos)
        {
            return evaluacion.Resultado with
            {
                Mensaje = "No se aplicó ninguna fila porque el archivo contiene errores críticos. Descargue el reporte por fila y campo para revisarlos.",
            };
        }

        if (evaluacion.FilasParaInsertar.Count == 0)
        {
            return evaluacion.Resultado;
        }

        var estadoActivoId = await (
            from estado in db.Estados.AsNoTracking()
            join cat in db.StateCategories.AsNoTracking() on estado.CategoriaEstadoID equals cat.Id
            where cat.Name == "Cliente" && estado.NombreEstado == "Activo"
            select (int?)estado.EstadoID
        ).FirstOrDefaultAsync(cancellationToken);

        if (estadoActivoId is null)
        {
            return evaluacion.Resultado with
            {
                TieneErroresCriticos = true,
                PuedeImportar = false,
                Mensaje = "No se encontró el estado Activo de la categoría Cliente.",
            };
        }

        await using var transaccion = await db.Database.BeginTransactionAsync(cancellationToken);

        try
        {
            var telefonosDeseados = evaluacion.FilasParaInsertar
                .Select(f => f.Telefono)
                .Distinct(StringComparer.OrdinalIgnoreCase)
                .ToList();

            var telefonosExistentes = await db.Telefonos
                .AsNoTracking()
                .Where(t => telefonosDeseados.Contains(t.Numero))
                .Select(t => t.Numero)
                .ToListAsync(cancellationToken);

            var conjuntoTelefonos = new HashSet<string>(telefonosExistentes, StringComparer.OrdinalIgnoreCase);

            foreach (var numero in telefonosDeseados)
            {
                if (conjuntoTelefonos.Add(numero))
                {
                    db.Telefonos.Add(new Telefono
                    {
                        Numero = numero,
                        TipoNumero = "Principal",
                    });
                }
            }

            await db.SaveChangesAsync(cancellationToken);

            foreach (var fila in evaluacion.FilasParaInsertar)
            {
                var correo = new Correo
                {
                    Email = fila.Correo,
                    TipoCorreo = "Principal",
                };
                var direccion = new Direccion
                {
                    DistritoID = fila.DistritoId,
                    DireccionExacta = fila.DireccionExacta,
                };

                db.Correos.Add(correo);
                db.Direcciones.Add(direccion);
                await db.SaveChangesAsync(cancellationToken);

                if (fila.TipoClienteId == 1)
                {
                    var personaExistente = await db.Personas
                        .SingleOrDefaultAsync(p => p.Cedula == fila.Identificacion, cancellationToken);

                    if (personaExistente is null)
                    {
                        db.Personas.Add(new Persona
                        {
                            Cedula = fila.Identificacion,
                            Nombre = fila.Nombre,
                            Apellido1 = fila.Apellido1,
                            Apellido2 = fila.Apellido2,
                            NumeroTelefono = fila.Telefono,
                            CorreoID = correo.CorreoId,
                            EstadoID = estadoActivoId.Value,
                        });
                    }
                    else
                    {
                        personaExistente.Nombre = fila.Nombre;
                        personaExistente.Apellido1 = fila.Apellido1;
                        personaExistente.Apellido2 = fila.Apellido2;
                        personaExistente.NumeroTelefono = fila.Telefono;
                        personaExistente.CorreoID = correo.CorreoId;
                    }

                    await db.SaveChangesAsync(cancellationToken);

                    db.Clientes.Add(new Cliente
                    {
                        TipoClienteID = 1,
                        Cedula = fila.Identificacion,
                        EmpresaID = null,
                        DireccionID = direccion.DireccionID,
                        EstadoID = estadoActivoId.Value,
                        TipoPagoID = fila.TipoPagoId,
                    });
                }
                else
                {
                    var empresa = new Empresa
                    {
                        Cedula = fila.Identificacion,
                        RazonSocial = fila.RazonSocial,
                        TipoClienteID = 2,
                        NumeroTelefono = fila.Telefono,
                        CorreoID = correo.CorreoId,
                        DireccionID = direccion.DireccionID,
                        EstadoID = estadoActivoId.Value,
                    };

                    db.Empresas.Add(empresa);
                    await db.SaveChangesAsync(cancellationToken);

                    db.Clientes.Add(new Cliente
                    {
                        TipoClienteID = 2,
                        Cedula = null,
                        EmpresaID = empresa.EmpresaID,
                        DireccionID = direccion.DireccionID,
                        EstadoID = estadoActivoId.Value,
                        TipoPagoID = fila.TipoPagoId,
                    });
                }

                await db.SaveChangesAsync(cancellationToken);
            }

            var detalleBitacora = $"Importadas={evaluacion.FilasParaInsertar.Count};Duplicadas={evaluacion.Resultado.FilasDuplicadas};Total={evaluacion.Resultado.TotalFilas};Archivo={evaluacion.Resultado.NombreArchivo}";
            if (detalleBitacora.Length > 200)
                detalleBitacora = detalleBitacora[..200];

            db.SecurityAudits.Add(new SecurityAudit
            {
                UserId = null,
                ActorUserId = actorUsuarioId,
                Event = "ImportacionClientes",
                Detail = detalleBitacora,
            });

            await db.SaveChangesAsync(cancellationToken);
            await transaccion.CommitAsync(cancellationToken);
        }
        catch
        {
            await transaccion.RollbackAsync(cancellationToken);
            throw;
        }

        var resumen = new ResumenImportacionClientes(
            nombreUsuario,
            DateTimeOffset.UtcNow,
            evaluacion.Resultado.TotalFilas,
            evaluacion.FilasParaInsertar.Count,
            evaluacion.Resultado.FilasDuplicadas,
            0);

        return evaluacion.Resultado with
        {
            PuedeImportar = false,
            Mensaje = $"Importación completada: se registraron {resumen.Importadas} cliente(s) en una sola transacción y se omitieron {resumen.DuplicadasOmitidas} duplicado(s).",
            Resumen = resumen,
        };
    }

    private async Task<CatalogosImportacionClientes> CargarCatalogosAsync(CancellationToken cancellationToken)
    {
        var cedulasFisicas = await db.Clientes
            .AsNoTracking()
            .Where(c => c.Cedula != null)
            .Select(c => c.Cedula!)
            .ToListAsync(cancellationToken);

        var cedulasJuridicas = await (
            from cliente in db.Clientes.AsNoTracking()
            join empresa in db.Empresas.AsNoTracking() on cliente.EmpresaID equals empresa.EmpresaID
            where empresa.Cedula != null
            select empresa.Cedula!
        ).ToListAsync(cancellationToken);

        var existentes = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
        foreach (var c in cedulasFisicas.Concat(cedulasJuridicas))
        {
            var limpia = c.Replace("-", string.Empty, StringComparison.Ordinal).Trim();
            if (!string.IsNullOrEmpty(limpia))
                existentes.Add(limpia);
        }

        var distritos = await (
            from d in db.Distritos.AsNoTracking()
            join c in db.Cantones.AsNoTracking() on d.CantonID equals c.CantonID
            join p in db.Provincias.AsNoTracking() on c.ProvinciaID equals p.ProvinciaID
            select new DistritoCatalogoImportacion(
                d.DistritoID,
                p.NombreProvincia,
                c.NombreCanton,
                d.NombreDistrito)
        ).ToListAsync(cancellationToken);

        var tiposPago = await db.TiposPago
            .AsNoTracking()
            .Select(t => new TipoPagoCatalogoImportacion(t.TipoPagoID, t.Descripcion))
            .ToListAsync(cancellationToken);

        return new CatalogosImportacionClientes(existentes, distritos, tiposPago);
    }
}

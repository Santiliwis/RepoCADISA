# RQNF-015 — Validación de datos en interfaz y servidor

## Descripción

Los campos obligatorios, formatos, rangos y relaciones se validan antes de
persistir tanto en la interfaz (frontend) como en el servidor (backend).

## Criterio de validación

Pruebas negativas y de borde: 100 % de los datos inválidos deben ser
rechazados sin escritura parcial.

## Matriz de validaciones

### Cliente

| Campo              | Tipo         | Regla                                    | UI  | Backend | Pruebas |
|--------------------|--------------|------------------------------------------|:---:|:-------:|:-------:|
| Tipo de cliente    | Obligatorio  | Solo 1 (física) o 2 (jurídica)           | OK  | OK      | OK      |
| Cédula física      | Formato      | Exactamente 9 dígitos                    | OK  | OK      | OK      |
| Cédula jurídica    | Formato      | Exactamente 10 dígitos                   | OK  | OK      | OK      |
| Nombre             | Obligatorio  | No vacío, máx 100 caracteres             | OK  | OK      | OK      |
| Primer apellido    | Obligatorio  | No vacío, máx 100 caracteres             | OK  | OK      | OK      |
| Segundo apellido   | Opcional     | Máx 100 caracteres                       | OK  | OK      | OK      |
| Razón social       | Obligatorio  | No vacío, máx 200 caracteres             | OK  | OK      | OK      |
| Teléfono           | Formato      | Exactamente 8 dígitos                    | OK  | OK      | OK      |
| Correo             | Formato      | Formato válido, dominio con TLD, máx 254 | OK  | OK      | OK      |
| Distrito           | Relación     | ID existente en la tabla Distrito        | OK  | OK      | OK      |
| Dirección exacta   | Obligatorio  | No vacío, máx 300 caracteres             | OK  | OK      | OK      |
| Condición de pago  | Relación     | ID existente en la tabla TipoPago        | OK  | OK      | OK      |

### Usuario / Login / Activación

| Campo              | Tipo         | Regla                                    | UI  | Backend | Pruebas |
|--------------------|--------------|------------------------------------------|:---:|:-------:|:-------:|
| Nombre completo    | Obligatorio  | No vacío, máx 150 caracteres             | OK  | OK      | OK      |
| Correo             | Formato      | Mismo formato que Cliente                | OK  | OK      | OK      |
| Rol                | Relación     | Debe estar en la lista permitida         | OK  | OK      | OK      |
| Contraseña         | Formato      | 12+ chars, mayúscula, minúscula, número  | OK  | OK      | OK      |
| Token activación   | Formato      | 64 caracteres hexadecimales              | OK  | OK      | OK      |

## Sin escritura parcial

Cuando alguna validación falla:

1. El servidor rechaza la petición antes de cualquier INSERT.
2. No se abre transacción porque las validaciones corren primero.
3. El repositorio de datos NO es invocado. Esto se prueba con mocks
   que cuentan las llamadas: LlamadasPersonaFisica == 0.
4. Se devuelve 400 Bad Request con un objeto errores que mapea
   cada campo inválido a su mensaje.

Ejemplo de respuesta de error:

    {
      "mensaje": "Revise los datos indicados antes de guardar.",
      "errores": {
        "cedula": "La cédula de persona física debe tener 9 dígitos.",
        "correo": "Ingrese un correo válido, por ejemplo nombre@dominio.com.",
        "telefono": "El teléfono debe tener 8 dígitos."
      }
    }

## Evidencia de ejecución

Comando: dotnet test
Resultado: Resumen de pruebas: total: 147; con errores: 0; correcto: 147.

## Archivos de prueba

- SGO.CADISA.Api.Tests/RQNF015_ValidacionesClienteTests.cs
- SGO.CADISA.Api.Tests/RQNF015_RegistroIntegracionTests.cs
- SGO.CADISA.Api.Tests/RQNF015_ValidacionesUsuarioTests.cs

## Archivos de validación (código)

Backend:
- Logicas/LogicaNegocio/Clientes/Validaciones/ValidacionesCliente.cs
- Logicas/LogicaNegocio/Clientes/RegistroClienteLogica.cs
- Logicas/LogicaNegocio/Clientes/ActualizarClienteLogica.cs
- SGO.CADISA.Api/AuthenticationEndpoints.cs

Frontend:
- FrontEnd/src/pages/ClientesPage.tsx
- FrontEnd/src/pages/UsersPage.tsx
- FrontEnd/src/pages/LoginPage.tsx

## Cómo reproducir

    dotnet test

Resultado esperado: total: 147; con errores: 0; correcto: 147

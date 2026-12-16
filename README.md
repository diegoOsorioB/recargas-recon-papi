# recargas-recon-papi

Process API para orquestar la conciliación de recargas telefónicas. Recibe solicitudes, registra ejecuciones, procesa proveedores de forma asíncrona mediante VM, consulta transacciones, genera archivos y consulta el estado de las ejecuciones.

## 1. Requisitos

- Anypoint Studio con Mule Runtime **4.11.0 EE**.
- JDK **17**.
- Maven configurado desde Anypoint Studio o desde consola.
- MySQL accesible desde la máquina donde se ejecuta Mule.
- `transacciones-sapi-sys` iniciado y accesible.
- `archivos-sapi` iniciado y accesible.
- Acceso a Microsoft Teams/Power Automate si se desea probar las notificaciones.
- Los tres proyectos importados en el mismo workspace o disponibles en sus repositorios.
- Configuracion de variables de entorno ${mule.key} y ${mule.env}

## 2. Orden de arranque

Iniciar los servicios en este orden:

1. MySQL y la base `recargas`.
2. `transacciones-sapi-sys` (puerto local de referencia: `8081`).
3. `archivos-sapi` (puerto local de referencia: `8083`).
4. `recargas-recon-papi`.

## 3. Configuración de propiedades

Revisar `config/dev-properties.yaml`, `common.yaml` y cualquier archivo de configuración referenciado desde el XML principal. Los nombres exactos de las claves deben coincidir con las expresiones `p('...')` del proyecto.

También configurar:
- `proveedores.activos`.
- `proveedores.archivos.<PROVEEDOR>`: prefijo, formato de fecha y extensión.
- `layout.<PROVEEDOR>`: nombre del módulo DataWeave asociado.
- `estatus.<PROVEEDOR>`: estatus que se consideran para conciliación.
- `entrega.tipo`: `local` o `ftp`.
- Ruta local de salida o parámetros del FTP.
- Host/ruta del flujo de Power Automate para notificaciones Teams.

Los valores deben corresponder con las claves utilizadas por los módulos DataWeave y con los proveedores registrados en la tabla `proveedor`.


Antes de iniciar PAPI:
1. Verificar que MySQL esté iniciado.
2. Confirmar que la base y las tablas existan.
3. Verificar permisos de lectura/escritura del usuario configurado.
4. Comprobar la conexión desde la configuración DB de Mule.


## 4. Scheduler

Configuración funcional de referencia:

```yaml
scheduler:
  cron: "0 0 2 * * ?"
  timezone: "America/Mexico_City"
```

El scheduler procesa el día calendario anterior en la zona `America/Mexico_City`. Para pruebas manuales, usar el endpoint POST en lugar de cambiar permanentemente el cron.

## 5. API y pruebas manuales

Consultar el RAML publicado en Anypoint Exchange para el contrato exacto. Operaciones principales:

- `POST /api/conciliaciones`: acepta una solicitud y devuelve `202 Accepted` con `idEjecucion`.
- `GET /api/conciliaciones/{idEjecucion}`: consulta el estado de una ejecución.

Ejemplo de cuerpo POST:

```json
{
  "fecha": "2026-11-29",
  "proveedores": ["ATT"]
}
```

Para probar trazabilidad:
- Enviar `x-correlation-id` en Headers para probar propagación explícita.
- Repetir sin ese header para comprobar que Mule genera un identificador automáticamente.
- Verificar el mismo identificador en PAPI, Transacciones SAPI y Archivos SAPI.

## 6. Ejecución desde Anypoint Studio

1. Importar el proyecto como **Anypoint Studio Project**.
2. Confirmar que el runtime asociado sea Mule Server 4.11.0 EE.
3. Revisar las propiedades del entorno local.
4. Iniciar dependencias en el orden indicado.
5. Clic derecho al proyecto → **Run As → Mule Application**.
6. Revisar la consola y esperar a que la aplicación indique que inició correctamente.

## 7. Ejecución y pruebas con Maven

Desde la carpeta raíz del proyecto:

```bash
mvn clean test "-Dmule.env=local" "-Dmule.key={key}"
```

Para ejecutar sin limpiar:

```bash
mvn test
```

Ejecutar con el JDK 17 configurado. Si Maven no encuentra el runtime o los plugins, revisar la configuración Maven y los repositorios de Anypoint/MuleSoft.

## 8. Archivos generados y entrega

La aplicación solicita a `archivos-sapi` iniciar, agregar contenido y finalizar:
- Archivo principal de conciliación.
- Archivo de rechazos cuando existan MSISDN inválidos.

La ruta de salida local conocida/configurada debe revisarse en el YAML. En la configuración utilizada durante las pruebas se ha manejado `${user.home}/conciliacion/salida`. El destino FTP depende de los parámetros configurados para cada ambiente.

## 9. Seguridad y observabilidad

- Se propaga `correlationId` entre las APIs.
- Los logs deben incluir `correlationId`, `idEjecucion` y proveedor.
- No registrar MSISDN completo, credenciales, tokens ni URL de webhook.
- No subir secretos al repositorio.
- Para despliegues, utilizar Secure Properties o variables de entorno.


## 10. Dependencias externas y consideraciones

- La URL de Power Automate/Teams es confidencial; configurarla fuera del código.
- El modo FTP requiere un servidor accesible y credenciales válidas.
- En despliegue remoto, `localhost` no apunta a tu PC: reemplazar hosts por URLs accesibles desde el runtime.
- El almacenamiento local de una réplica cloud puede ser efímero; para archivos de entrega utilizar un destino persistente.

## 11. Validaciones conocidas

- MUnit: cobertura igual o superior al 80% reportada durante las pruebas locales.
- Prueba local de volumen ALTAN: 500,000 transacciones en 6 min 45 s.
- La medición anterior fue local y **no demuestra todavía** el requisito de 0.2 vCore.

# Inventarios

Aplicación Flutter para consultar existencias, administrar categorías y registrar entradas y salidas. También permite relacionar el consumo de repuestos con órdenes de mantenimiento. El cliente usa la [API del equipo](https://github.com/avileslucasluis-coder/api-mantenimiento), desarrollada con NestJS, Prisma y PostgreSQL.

[Descargar la versión Android](https://github.com/avileslucasluis-coder/App-mantenimiento/releases/tag/v1.0.0) · [API en Render](https://api-mantenimiento-p7k1.onrender.com) · [Estado del servicio](https://api-mantenimiento-p7k1.onrender.com/health)

## Pantallas

| Productos | Categorías | Movimientos |
| --- | --- | --- |
| ![Productos y existencias](docs/capturas/productos.png) | ![Categorías del inventario](docs/capturas/categorias.png) | ![Historial de movimientos](docs/capturas/movimientos.png) |

Flutter renderiza estas pantallas con datos de ejemplo locales. Para reproducirlas, ejecuta `flutter test tool/capturas.dart` desde la raíz del proyecto.

## Equipos

Desde Perfil abre Equipos. Busca por código, nombre, ubicación o marca y combina el filtro de categoría con Operativos o En mantenimiento. La marca y la categoría se pueden quitar al editar. El estado depende de las órdenes abiertas. Para probar estos cambios usa la API de `main` con su migración aplicada en una base de pruebas. La versión Android 1.0.0 es anterior a este cambio.

## Qué puedes hacer

- Crear categorías, productos y equipos como administrador.
- Registrar entradas y salidas de inventario como administrador o bodeguero.
- Abrir órdenes preventivas o correctivas para un equipo.
- Desde una orden abierta, usar repuestos: la salida descuenta stock y queda vinculada al mantenimiento.
- Consultar historial, buscar, filtrar y recorrer listas paginadas.
- Cerrar una orden. El equipo vuelve a operativo cuando no tiene órdenes abiertas.

El stock no se modifica desde el formulario de producto. Una salida mayor al disponible se rechaza sin guardar un movimiento parcial. Los movimientos son históricos: no se editan ni eliminan.

## Requisitos

- Flutter 3.44.4 o compatible con Dart 3.12 o superior.
- Node.js 24.15 o superior recomendado para las herramientas actuales de NestJS.
- Docker Desktop para la base local, o PostgreSQL/Supabase configurado.
- Chrome para web; Android Studio y un dispositivo o emulador para Android.

## 1. Iniciar la API

En PowerShell:

```powershell
cd 'C:\ejercicio en clase\api-mantenimiento'
npm ci
# Solo si aún no tienes .env:
Copy-Item .env.example .env
```

Edita `.env`: cambia `DB_PASSWORD`, usa esa misma contraseña en `DATABASE_URL`, establece un `JWT_SECRET` aleatorio de al menos 32 caracteres y configura `ADMIN_EMAIL` y `ADMIN_PASSWORD` (mínimo 10 caracteres). No publiques este archivo.

En este equipo ya se creó un `.env` local con valores aleatorios. No lo sobrescribas: consulta allí las credenciales del administrador.

```powershell
docker compose up -d
npm run db:generate
npm run db:migrate
npm run build
npm run start:prod
```

- Estado: http://localhost:3000/health
- Documentación: http://localhost:3000/docs
- PostgreSQL local: puerto 5544. No utiliza las bases de otros proyectos.

El administrador se crea al iniciar la API. Si ya existe, cambiar `ADMIN_PASSWORD` no modifica su contraseña automáticamente. El registro público siempre crea un BODEGUERO.

## 2. Ejecutar la app

En otra terminal:

```powershell
cd C:\app-mantenimiento
flutter pub get
flutter run -d chrome --web-port=5173 --dart-define=API_URL=http://localhost:3000
```

Usa `localhost`, no `127.0.0.1`, en el navegador para coincidir con `CORS_ORIGINS`. La URL de la API se define al compilar; no contiene credenciales. Si falta, la app muestra una pantalla de configuración.

Para un emulador Android:

```powershell
flutter run --dart-define=API_URL=http://10.0.2.2:3000
```

Para un teléfono físico, sustituye la URL por la IP LAN del computador y usa la misma red. El HTTP local está habilitado solo en la variante debug; para una versión distribuible usa una API HTTPS.

## 3. Primer recorrido

1. Inicia sesión con el administrador configurado en `.env`.
2. En Inventario, abre Categorías y crea una categoría, por ejemplo Repuestos.
3. Crea un producto con código, nombre, categoría, precio, unidad y stock mínimo. Empieza con stock cero.
4. En Actividad, registra una Entrada para ese producto.
5. En Equipos, crea un equipo indicando código, nombre y ubicación.
6. En Órdenes, crea un mantenimiento y selecciona el equipo.
7. Abre la orden y pulsa Usar repuestos. Selecciona el producto y la cantidad; la orden ya está vinculada.
8. Consulta el stock actualizado en Inventario y los repuestos usados en el detalle de la orden.
9. Cierra la orden cuando termine el trabajo.
10. Prueba con una cuenta registrada desde Crear cuenta de bodeguero: puede consultar y registrar movimientos, pero no administrar catálogos ni cerrar órdenes.

Los selectores permiten buscar y paginar; pulsa Enter para aplicar su búsqueda. El botón Quitar filtro también permite quitar una selección opcional.

## Roles

| Operación | ADMIN | BODEGUERO |
|---|---|---|
| Consultar todos los módulos | Sí | Sí |
| Crear, editar y eliminar categorías/productos/equipos | Sí | No |
| Abrir y cerrar mantenimientos | Sí | No |
| Registrar entradas y salidas | Sí | Sí |

La API verifica los permisos aunque se intente acceder mediante una URL directa. El token se guarda con `flutter_secure_storage`; ante un 401 se limpia la sesión. En web usa HTTPS al publicar y evita equipos compartidos.

## Estructura y convenciones

```text
lib/
  core/theme/          Tema Material 3 y espaciados
  data/models/         Datos recibidos de la API
  data/repositories/   Contratos, cliente Dio e implementación HTTP
  providers/           Sesión y estado por entidad
  ui/atoms/            Botones, campos y badges
  ui/molecules/        Búsqueda, filtros y mensajes
  ui/organisms/        Tarjetas y estados de lista
  ui/templates/        Navegación adaptable
  ui/pages/            Pantallas y formularios
```

Cada carpeta expone un archivo de exportaciones. Por ejemplo:

```dart
// molecules.dart
export 'app_snack_bar.dart';
export 'filter_chips_row.dart';
export 'search_field.dart';

// En una pantalla
import '../molecules/molecules.dart';
```

Los consumidores importan el archivo de su grupo. Los archivos de una misma carpeta mantienen imports directos entre sí para evitar ciclos. Los paquetes externos conservan sus imports explícitos.

Los providers dependen del contrato `GestionRepository`, no de Dio. Cada entidad tiene su provider; las pantallas reutilizan listas y formularios comunes. Los organismos reciben datos y callbacks. La navegación usa `go_router` con protección de sesión y rol. Los colores y espaciados salen del tema; el perfil permite elegir tema claro, oscuro o del sistema.

## Verificación

```powershell
flutter analyze
flutter test
flutter build web --dart-define=API_URL=http://localhost:3000
```

Las 67 pruebas de Flutter cubren carga, filtros combinados de equipos, errores, guardado, respuestas atrasadas, dispose, sesión, validación de login, rutas protegidas y widgets.

El detalle tiene su propio `RegistroProvider`. El formulario usa `FormularioProvider` para conservar las referencias elegidas y descartar respuestas tardías. Los selectores consultan una colección independiente para conservar la página y los filtros de la pantalla principal.

Para verificar la integración, sigue las instrucciones de la API para una instancia local y una base PostgreSQL de pruebas terminada en `_test`. Habilita `TEST_ALLOW_WRITES=1` solo en ese entorno y ejecuta en la carpeta de la API

```powershell
npm run test:integration
```

Estas 8 pruebas crean registros identificados para la prueba y los conservan como historial en la base local: permisos, CRUD, validación, consumo de repuestos, salida excesiva, concurrencia y cierre de órdenes. No ejecutes esta suite contra producción.

## Compilación y entrega

```powershell
flutter build web --dart-define=API_URL=https://api-mantenimiento-p7k1.onrender.com
flutter build apk --release --dart-define=API_URL=https://api-mantenimiento-p7k1.onrender.com
```

El archivo Android se genera en `build/app/outputs/flutter-apk/app-release.apk`. La versión candidata es `1.1.0+2`, con nombre visible Inventarios e identificador Android `ec.aitec.app_mantenimiento`. La salida web queda en `build/web`.

### Firma de Android

El responsable de la publicación debe conservar una copia segura de la clave y las contraseñas. Para actualizar la aplicación instalada se necesita la misma firma y un código de versión superior. Para desarrollo local basta con la compilación de depuración.

Gradle busca `android/key.properties` o, en su ausencia, `~/.android/inventarios-release/key.properties`. Define `storeFile` con la ruta absoluta del almacén, `keyAlias`, `storePassword` y `keyPassword`. Mantén el almacén fuera del repositorio. La compilación de publicación requiere credenciales de firma propias.

## Demostración

Consulta la [guía de pruebas y tareas](referencias/estado-entrega.md). Antes de la sesión abre el enlace de estado y espera a que la API responda. Para las operaciones que cambian existencias utiliza datos de prueba en una instancia aislada.

## Problemas habituales

- **No conecta:** comprueba `/health`, la URL de compilación y que Docker y la API estén encendidos.
- **CORS en web:** añade el origen exacto del navegador a `CORS_ORIGINS`, separado por comas, y reinicia la API.
- **401:** vuelve a iniciar sesión; el token dura 8 horas.
- **409 al eliminar:** el registro tiene relaciones o historial; consérvalo.
- **409 al consumir:** revisa stock y que la orden siga abierta. Si hubo cambios simultáneos, actualiza y reintenta.
- **Lista vacía:** revisa búsqueda y filtros. El historial de un equipo o producto aplica un filtro al módulo correspondiente.


## Diseño

El tema claro y el oscuro comparten la semilla Material 3 `#00695C`. El tema claro ajusta superficies y colores de estado al prototipo. La distribución se adapta al ancho del dispositivo. Sigue pendiente la comparación completa de pantallas con Figma.

## Automatización

El flujo `.github/workflows/ci.yml` ejecuta análisis, pruebas y compilación web en cada push o Pull Request. La dirección local usada en esa compilación solo sirve para verificar el build, no es una entrega de producción.

## Procedencia

La base inicial procede del [material de clase de Alex García](https://github.com/alegarciaaitec/app-mantenimiento). Este repositorio inicia un historial propio a partir de su importación; se conserva el crédito del material original en [PROCEDENCIA.md](PROCEDENCIA.md).

## Publicación web en Render

La app Flutter se publica como **Static Site** y consume la API existente; ambos módulos comparten esa API y su base de datos.

- Repositorio: `avileslucasluis-coder/App-mantenimiento`.
- Rama: `feat/gestion-integrada`.
- Build Command: `bash scripts/build-render.sh`.
- Publish Directory: `build/web`.
- Variable `API_URL`: `https://api-mantenimiento-p7k1.onrender.com`.
- Variable `SKIP_INSTALL_DEPS`: `true`.

El script instala Flutter 3.44.4 y compila en modo release. `render.yaml` permite crear el sitio mediante Blueprint. El cliente solo recibe la URL pública de la API; no se deben colocar contraseñas de PostgreSQL ni JWT_SECRET en el sitio estático.

El dominio publicado es `https://inventarios-mantenimiento-web.onrender.com`. Ese origen debe permanecer en `CORS_ORIGINS` **del servicio de la API**, conservando los demás orígenes necesarios separados por comas. Si cambia el dominio, actualizar esta variable y volver a desplegar la API. La ruta de movimientos es `/#/movimientos` y requiere iniciar sesión.

La comprobación del 2 de diciembre de 2026 confirmó las cuatro categorías de referencia (Herramientas, Eléctricos, Seguridad y Plomería) y estos datos en la web de producción:

| Código | Producto | Precio | Stock |
| --- | --- | ---: | ---: |
| HER-0012 | Taladro percutor 650W | 48.90 | 24 |
| ELE-0031 | Cable eléctrico 12 AWG (rollo) | 62.00 | 4 |
| EPP-0007 | Casco de seguridad | 12.50 | 0 |
| EPP-0015 | Guantes de nitrilo (caja) | 9.75 | 56 |

Esta tabla documenta una verificación puntual; los movimientos posteriores pueden cambiar las existencias. No volver a cargar estos productos como parte del despliegue. Esta comprobación de datos no certifica equivalencia visual píxel por píxel con Figma.


### Adaptación visual de Inventarios

Las capturas del diseño del examen guían la navegación Productos / Categorías / Movimientos / Perfil, el perfil por rol, los estados de lista y los formularios. Equipos, órdenes, apariencia y galería se abren desde el menú del perfil. El formulario de producto conserva la unidad existente al editar; los productos nuevos usan `unidad`. El detalle permite abrir el registro de movimiento con el producto seleccionado.

Las contraseñas mantienen el mínimo de 10 caracteres exigido por la API (la referencia gráfica muestra 8). La comparación exacta de medidas y los estados restantes queda pendiente de las referencias adicionales. No se ha verificado equivalencia píxel por píxel.

### Tarea 01: identidad visual compartida

La rama `tarea-01-tema` unifica Inventarios y Mantenimiento bajo la semilla
Material 3 `#00695C`, tanto en modo claro como oscuro. El modo claro conserva
la paleta del diseño Figma. Esta es una mejora sobre el proyecto ya integrado;
no representa una reconstrucción del historial de clases.

Validación: `flutter analyze` y `flutter test`. Las pruebas de tema comprueban
la misma identidad entre módulos y la conservación de la paleta de referencia.

## Tarea 07 · Sesión y roles

Un 401 indica credenciales inválidas o una sesión vencida. Un 403 significa que el usuario autenticado carece de permiso. Solo un 401 de la sesión vigente invalida su token. Un error de conexión permite volver a intentar la restauración.

En Android se usa almacenamiento seguro en lugar de preferencias generales porque el token permite actuar como el usuario. Ocultar los controles administrativos mejora la interfaz, pero cada solicitud requiere autorización en la API. El router escucha los cambios mediante `refreshListenable` y vuelve a evaluar las rutas sin navegación manual desde el formulario.

El perfil de bodega permite registrar movimientos y consultar el inventario. Las altas y ediciones de productos y categorías requieren ADMIN. El servidor exige contraseñas de al menos diez caracteres.

## Tarea 08 · Movimientos

El historial conserva cada entrada y salida. Para corregir un error se registra un movimiento compensatorio con su motivo. El servidor actualiza el saldo dentro de la misma transacción que inserta el movimiento. La app recarga el producto y el listado después del registro.

El saldo de la pantalla puede quedar desactualizado si otra persona retira unidades antes de la confirmación. Por eso se comprueba el 409 incluso si el formulario validó la cantidad. El usuario conserva los datos y puede corregirlos. ADMIN y BODEGUERO pueden registrar movimientos.

## Tarea 09 · Android

El manifiesto incluye INTERNET y el nombre Inventarios. El recurso original es `assets/icon/inventarios.png` (1024 × 1024). Para regenerar las densidades de Android ejecuta `dart run flutter_launcher_icons`. El dibujo se puede reconstruir con `flutter test tool/icono.dart`.

Las pruebas de acceso utilizan mocktail para comprobar el envío único del formulario válido y el bloqueo de datos incompletos. Para repetirlas ejecuta `flutter test test/acceso_mock_test.dart`. Antes de publicar, comprueba la instalación firmada, la compatibilidad de la API y el acceso de ambos roles. La versión pública 1.0.0 y la candidata 1.1.0 son distintas.

### Recorrido de prueba con datos locales

| Acceso rechazado | Catálogo del bodeguero | Salidas filtradas |
| --- | --- | --- |
| ![Credenciales inválidas](docs/capturas/acceso.png) | ![Sin alta de productos](docs/capturas/bodeguero.png) | ![Solo salidas](docs/capturas/salidas.png) |

| Entrada de 10 | Ejemplo de saldo de 4 a 14 | Salida excesiva | Confirmación |
| --- | --- | --- | --- |
| ![Entrada](docs/capturas/entrada.png) | ![Saldo ilustrativo](docs/capturas/saldo.png) | ![Exceso](docs/capturas/exceso.png) | ![Confirmación](docs/capturas/confirmar.png) |

Estas vistas reproducen estados de la interfaz con datos simulados. La verificación de persistencia corresponde a la integración de la API con PostgreSQL.

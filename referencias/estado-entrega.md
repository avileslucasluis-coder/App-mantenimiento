# Estado de la entrega de Inventarios

## Candidata Android 1.1.0+2

La versión publicada v1.0.0 corresponde a una entrega anterior. Las tareas 07 a 09 se presentan para revisión en orden. Antes de publicar la actualización hay que comprobar el comportamiento con la API de destino.

| Guía publicada | Mejora comprobada | PR |
| --- | --- | --- |
| tarea-01-tema | Identidad Material 3 compartida | #3 |
| tarea-02-atomos | Autocompletado y sugerencias en campos de acceso | #4 |
| tarea-03-prototipo | Historial por producto y actualización del stock | #5 |
| tarea-04-provider | Listas y filtros protegidos contra mutación externa | #6 |
| tarea-05-dio-categorias | Código HTTP y tiempos de espera de Dio | #7 |

| tarea-06-equipos | Filtros por categoría, marca y estado | #12 |
| tarea-07-auth | Almacenamiento, roles y cierre de sesión | #13 |
| tarea-08-movimientos | Historial, saldo exacto y rechazos | #14 |
| tarea-09-release | Pruebas con mocktail, icono y preparación de Android | Esta rama |

El PR #12 se integró mediante #11. Los PR #8 y #9 cubren respuestas tardías de sesión y validación de salidas. Las ramas conservan el historial de una app que ya tenía funcionalidades antes de iniciar estas entregas. La tabla identifica cambios, no acredita por sí sola la aprobación de las guías.

## Demostración con datos de prueba

1. Acceder como administrador y crear una categoría y un producto.
2. Registrar una entrada de cuatro unidades. Volver al detalle y consultar el historial.
3. Intentar retirar cinco unidades. Corregir a cuatro y confirmar la salida.
4. Comprobar el stock agotado y las dos operaciones en el historial.
5. Entrar como bodeguero y contrastar los permisos de edición y registro.
6. Volver al perfil de administrador, crear un equipo y abrir una orden de mantenimiento.
7. Registrar otra entrada para reponer existencias. Desde la orden, registrar una salida y comprobar el vínculo en el historial.

## Preparación de la sustentación

- Mostrar el historial de entradas y salidas y explicar por qué el stock solo cambia mediante movimientos.
- Contrastar el acceso de ambos roles, cerrar y abrir la app y comprobar la persistencia de la sesión.
- Explicar el recorrido de la solicitud desde el widget hasta el provider, el contrato de repositorio y Dio.
- Identificar qué hizo cada integrante y qué pruebas ejecutó. La cuenta que fusionó un PR no acredita por sí sola su autoría.
- Contrastar las capturas locales con la copia de Figma y repetir la demostración en un dispositivo con la API de destino.

# Estado de la entrega de Inventarios

## Verificación del 13 de diciembre de 2026

Se aplicaron juntos los cambios de los PR #3 a #9 en una copia temporal basada
en f2a0d6a. Flutter no encontró incidencias y las 42 pruebas pasaron.
Los resultados describen esa copia. Cada PR se revisa por separado antes de integrarlo.

| Guía publicada | Mejora comprobada | PR |
| --- | --- | --- |
| tarea-01-tema | Identidad Material 3 compartida | #3 |
| tarea-02-atomos | Autocompletado y sugerencias en campos de acceso | #4 |
| tarea-03-prototipo | Historial por producto y actualización del stock | #5 |
| tarea-04-provider | Listas y filtros protegidos contra mutación externa | #6 |
| tarea-05-dio-categorias | Código HTTP y tiempos de espera de Dio | #7 |

Los PR #8 y #9 cubren respuestas tardías de sesión y validación de salidas.
La clase 06 del repositorio de referencia cubre equipos. Las tareas de inventarios se deben contrastar con sus enunciados cuando estén disponibles. Estos cambios
amplían una aplicación existente y no certifican el cumplimiento completo de cada guía.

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
- Revisar las guías 06 a 09 cuando se publiquen y comparar cada pantalla con la copia de Figma.

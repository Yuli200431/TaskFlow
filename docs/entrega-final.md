
# Presentación escrita de TaskFlow

## 1. Proyecto

- **Repositorio:** https://github.com/Yuli200431/TaskFlow
- **APK:** app-release.apk (51.8 MB), generado en modo release e instalado en un dispositivo Android.
- **Problema que resuelve:** TaskFlow facilita la organización de las actividades académicas y el seguimiento de las tareas pendientes. Permite consultar, crear, editar y eliminar tareas mediante una aplicación móvil.
- **Usuario objetivo:** Estudiantes que necesitan organizar sus actividades y entregas académicas semanales.
- **Historial:** El repositorio reúne los avances de las 16 sesiones del curso.

## 2. Resultado de la aplicación

![Listado remoto de tareas](capturas/01-lista.jpeg)

Se visualiza el listado de tareas obtenidas desde la API, mostrando su título, prioridad y estado de finalización.

![Detalle de una tarea](capturas/02-detalle.jpeg)

Al seleccionar una tarea del listado, se presenta su información detallada y las acciones disponibles.

![Formulario y validación](capturas/03-formulario.jpeg)

El formulario permite registrar nuevas tareas y validar los campos obligatorios.

![Error recuperable y Reintentar](capturas/04-error.jpeg)

Ante la ausencia de conexión a Internet, la aplicación muestra un mensaje de error y proporciona la opción Reintentar para recuperar la carga de tareas.

## 3. Cómo funciona

- **Arquitectura:** View → ViewModel → Repository → TaskApiService → API.

- **API y endpoints utilizados:** JSONPlaceholder (https://jsonplaceholder.typicode.com).

  | Método | Endpoint | Operación |
  |---|---|---|
  | GET | /todos?userId=2 | Consultar tareas. |
  | POST | /todos | Crear tareas. |
  | PATCH | /todos/:id | Actualizar tareas. |
  | DELETE | /todos/:id | Eliminar tareas. |

- **Flujo comprobado:** Consulta del listado remoto, visualización del detalle de una tarea, acceso al formulario y manejo de errores de conexión.

- **Pruebas:** El comando `flutter analyze` finalizó sin problemas (No issues found!) y `flutter test` ejecutó correctamente las seis pruebas automatizadas (+6: All tests passed!).

- **Limitación conocida:** JSONPlaceholder simula las operaciones POST, PATCH y DELETE, por lo que los cambios no se almacenan permanentemente en el servidor.

# TaskFlow

Aplicación móvil desarrollada con Flutter y Dart para la
organización y gestión de tareas académicas.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Alcance de TaskFlow

Problema: necesito organizar actividades académicas y saber cuáles faltan.
Usuario objetivo: estudiante que planifica entregas semanales.

### Historias de usuario y criterios de aceptación
1. Como estudiante, quiero listar mis tareas para ver qué debo hacer.
   Criterio: la lista muestra título, prioridad y estado de cada tarea.
2. Como estudiante, quiero abrir una tarea para leer su descripción.
   Criterio: al tocar una tarjeta aparece el detalle de la tarea elegida.
3. Como estudiante, quiero crear una tarea para registrar un pendiente.
   Criterio: el formulario guarda una tarea válida y la lista la muestra.
4. Como estudiante, quiero editar una tarea para corregir sus datos.
   Criterio: los cambios guardados aparecen en lista y detalle.
5. Como estudiante, quiero eliminar una tarea terminada para limpiar la lista.
   Criterio: después de confirmar, la tarea desaparece de la lista.

### Modelo de datos
Task: id (entero único), title (texto), description (texto),
priority (Alta, Media o Baja), isCompleted (verdadero/falso),
userId (entero que identifica al usuario de prueba).

### Pantallas previstas
Lista: tarjetas de tareas y acción para crear.
Detalle: información completa y futuras acciones de editar o eliminar.
Formulario: campos de título, descripción y prioridad.

### Requisitos no funcionales
La navegación debe tener textos comprensibles.
Un id inexistente debe mostrar un mensaje en vez de cerrar la app.

### Contrato de API que necesitaremos
GET /tasks        listar tareas
GET /tasks/:id    consultar detalle
POST /tasks       crear tarea
PATCH /tasks/:id  actualizar tarea
DELETE /tasks/:id eliminar tarea

La API concreta se elegirá después. Estas rutas son requisitos, no
direcciones de un servidor ya conectado.


### Contrato JSON de Task

La aplicación utilizará una estructura JSON para representar
la información de cada tarea.

Ejemplo de una tarea:

```json
{
  "id": 1,
  "title": "Revisar requisitos de la Etapa 3",
  "description": "Analizar las nuevas indicaciones del proyecto ForáneoGo",
  "priority": "Alta",
  "isCompleted": true,
  "userId": 1
}
```

El contrato establece los campos y tipos de datos que
debe contener una tarea:

- id: número entero que identifica la tarea.
- title: cadena de texto con el título.
- description: cadena de texto con la descripción.
- priority: cadena de texto con la prioridad.
- isCompleted: valor booleano que indica su estado.
- userId: número entero que identifica al usuario.

El método Task.fromJson permite convertir esta estructura
JSON en un objeto Task de Dart.

Actualmente se utilizan datos locales de ejemplo.
La conexión con una API queda prevista para futuras sesiones.


## API de tareas

En la Sesión 07 se integró una API REST en TaskFlow utilizando Dio, con el objetivo de obtener tareas desde un servidor y mostrarlas en la aplicación mediante la arquitectura MVVM.

### Endpoint utilizado

- **API:** JSONPlaceholder
- **URL base:** https://jsonplaceholder.typicode.com
- **Endpoint:** `/todos`
- **Método HTTP:** GET
- **Parámetro:** `userId=2`
- **URL completa:** https://jsonplaceholder.typicode.com/todos?userId=2

Se seleccionó el usuario 2 para comprobar que TaskFlow puede consultar tareas de diferentes usuarios.

### Campos recibidos

La API proporciona cuatro campos:

- `userId`: identificador del usuario.
- `id`: identificador de la tarea.
- `title`: título de la tarea.
- `completed`: estado de finalización.

### Adaptación al modelo Task

El modelo de TaskFlow conserva seis campos. Como la API no proporciona descripción ni prioridad, se utilizan los siguientes valores predeterminados:

- `description`: Sin descripción (API).
- `priority`: Sin prioridad (API).

Además, el campo `completed` se convierte en `isCompleted` mediante `Task.fromJson()`.

### Arquitectura utilizada

La aplicación mantiene la arquitectura MVVM y utiliza la siguiente secuencia:

Service → Repository → ViewModel → Interfaz.

`TaskApiService` realiza la solicitud HTTP mediante Dio. `RemoteTaskRepository` obtiene y conserva temporalmente los datos. `TasksViewModel` administra las tareas y notifica a la interfaz mediante Provider.

### Actualización del estado

Cuando se marca una tarea como completada, el cambio se realiza únicamente en memoria. Todavía no se envía una actualización al servidor, por lo que al reiniciar la aplicación se recupera el estado original de la API.

## Sesión 08 — Estados de carga, éxito, vacío y error

En esta sesión se implementó el manejo de los estados de la consulta remota de tareas mediante ChangeNotifier, Provider, context.watch y context.read.

### Estados de la aplicación

| Estado | Comportamiento | Prueba realizada |
|---|---|---|
| Carga | Indicador circular y mensaje «Cargando tus tareas...». | Se presionó el icono de actualización. |
| Éxito | Listado remoto con la cantidad de tareas disponibles. | Se consultó la API con el parámetro userId = 2 y conexión a internet. |
| Vacío | Icono, mensaje informativo y botón Actualizar. | Se cambió temporalmente el parámetro userId a 9999. |
| Error | Icono, mensaje de error y botón Reintentar. | Se desactivó la conexión a internet y se actualizó el listado. |

### Trabajo autónomo incremental

Se personalizaron los mensajes, iconos y botones de los diferentes estados de TaskFlow. También se incorporó un contador de tareas en la barra superior.

Se comprobó que el botón Reintentar permite recuperar el listado remoto después de restablecer la conexión a internet, sin necesidad de reiniciar la aplicación.

Se conservó la navegación al detalle, la actualización mediante el gesto de deslizar hacia abajo y la opción de marcar tareas como completadas de manera local.

Finalmente, se restauró el parámetro userId = 2 para mantener la consulta remota de tareas.

## Sesión 10: Operaciones HTTP con POST, PATCH y DELETE

En esta sesión se completó el flujo CRUD de TaskFlow mediante la integración de nuevas operaciones HTTP utilizando Dio y la API REST de JSONPlaceholder.

### Funcionalidades implementadas

- Creación de tareas desde un formulario mediante POST.
- Edición del título de una tarea mediante PATCH.
- Eliminación de tareas mediante DELETE.
- Diálogo de confirmación antes de eliminar una tarea.
- Validación del título durante la edición.
- Mensajes de éxito y error mediante SnackBar.
- Actualización del listado después de recibir una respuesta exitosa de la API.

### Arquitectura

Se mantuvo la arquitectura MVVM, incorporando las nuevas operaciones en las capas Service, Repository y ViewModel. También se actualizó el repositorio local para mantener la compatibilidad con el contrato TaskRepository.

### Persistencia simulada

JSONPlaceholder simula las operaciones de escritura, por lo que los cambios realizados mediante POST, PATCH y DELETE no se almacenan permanentemente en el servidor.

Las modificaciones se mantienen temporalmente en memoria durante el uso de la aplicación. Al realizar una nueva consulta a la API, se recuperan los datos originales.

La descripción y la prioridad de las tareas creadas se conservan localmente. La fecha opcional permanece disponible en el formulario, pero todavía no se incorpora al modelo Task.

### Trabajo autónomo incremental

Se implementó el flujo de creación, edición y eliminación de tareas, utilizando mapas JSON, diálogos de confirmación y mensajes de retroalimentación al usuario.

## Sesión 11: Manejo de errores y recuperación

En esta sesión se mejoró el manejo de errores de TaskFlow, permitiendo distinguir diferentes problemas durante la comunicación con la API REST de JSONPlaceholder y mostrar mensajes comprensibles al usuario.

### Funcionalidades implementadas

- Creación de la excepción personalizada `TaskFailure`.
- Identificación de errores de conexión a Internet.
- Manejo de tiempos de espera agotados.
- Identificación de respuestas HTTP incorrectas.
- Manejo de errores de formato y tipo de datos.
- Mensajes personalizados mediante `errorMessage` y `SnackBar`.
- Reintento de carga de tareas.
- Control de operaciones simultáneas mediante `isSaving`.
- Deshabilitación de acciones durante las solicitudes HTTP.
- Indicadores visuales durante las operaciones de escritura.
- Restablecimiento del estado de los botones mediante bloques `finally`.

### Arquitectura

Se mantuvo la arquitectura MVVM con Repository y Provider. El manejo de errores se centralizó en `RemoteTaskRepository` mediante el método privado `_execute()`, utilizado en las operaciones GET, POST, PATCH y DELETE.

El ViewModel administra los estados de carga y guardado, mientras que las pantallas presentan los mensajes correspondientes sin realizar solicitudes HTTP directamente.

### Trabajo autónomo incremental

Se incorporaron mecanismos para distinguir errores de conexión y respuestas HTTP, evitar solicitudes simultáneas y permitir la recuperación de la aplicación mediante el reintento de carga.

### Pruebas de funcionamiento

- Error de conexión al desactivar Internet.
- Error HTTP 404 mediante una ruta inexistente.
- Recuperación de la carga al restablecer la conexión y la ruta original.
- Control de envíos repetidos durante las operaciones CRUD.

La ruta utilizada temporalmente para provocar el error HTTP debe restaurarse a `/todos` antes de publicar el avance.
- Deshabilitación del botón Guardar durante la creación de tareas.
- Conservación de los datos del formulario ante errores de comunicación.
- Cierre del formulario únicamente después de una creación exitosa.

## Sesión 12: Pruebas unitarias y de widgets

En esta sesión se incorporaron pruebas automatizadas para comprobar el funcionamiento de los componentes principales de TaskFlow sin depender de la conexión a Internet ni de la API REST de JSONPlaceholder.

### Funcionalidades implementadas

- Prueba unitaria de conversión de JSON al modelo Task.
- Implementación de FakeTaskRepository con datos en memoria.
- Prueba del estado vacío del ViewModel.
- Prueba de manejo de errores y recuperación del ViewModel.
- Prueba de validación del título obligatorio del formulario.
- Prueba de visualización del estado vacío de la lista.
- Prueba de visualización de errores y funcionamiento del botón Reintentar.

### Trabajo autónomo incremental

Se implementaron seis pruebas automatizadas: tres pruebas unitarias y tres pruebas de widgets. Estas utilizan un repositorio falso en memoria para comprobar el comportamiento de la aplicación sin realizar solicitudes HTTP reales.

### Ejecución de pruebas

```shell
flutter analyze
flutter test
flutter test --no-pub
```

Las evidencias de ejecución se encuentran en `docs/evidencias/sesion12/`.

## Sesión 13: Preferencias locales

- Implementación de SharedPreferencesAsync.
- Lectura y escritura asíncrona del nombre del usuario.
- Pantalla de configuración para personalizar el nombre.
- Recuperación del nombre después de reiniciar la aplicación.
- Saludo personalizado en el encabezado del listado de tareas.

El nombre se almacena localmente como una preferencia
del usuario y no representa una sesión autenticada.


## Sesión 14: Búsqueda, filtros y accesibilidad básica

- Búsqueda de tareas por título sin distinguir mayúsculas.
- Filtro de tareas pendientes.
- Combinación de búsqueda y filtro de estado.
- Lista derivada sin modificar los datos originales.
- Contador de tareas visibles.
- Botón para limpiar filtros.
- Mensaje cuando no existen coincidencias.
- Etiquetas accesibles y tooltips.
- Identificación textual y visual del estado de las tareas.
- Conservación de las preferencias locales de la sesión 13.

### Evidencias

- [Filtros activos](docs/evidencias/sesion14/01_filtros_activos.png)
- [Filtros limpiados](docs/evidencias/sesion14/02_filtros_limpiados.png)


## TaskFlow

**Problema:** Necesidad de organizar las actividades académicas
e identificar las tareas pendientes.

**Usuario objetivo:** Estudiantes que necesitan planificar
sus actividades y entregas semanales.

## Requisitos

- Flutter SDK.
- Android SDK.
- Emulador Android o teléfono Android.

## Instalación

Desde la raíz del proyecto, ejecutar:

```shell
flutter pub get
flutter run
```

## Arquitectura

TaskFlow utiliza la arquitectura MVVM y el patrón Repository.

View → ViewModel → Repository → TaskApiService → API.

- View: presenta la información al usuario.
- ViewModel: administra el estado y las operaciones de las tareas.
- Repository: gestiona el acceso a los datos.
- TaskApiService: realiza las solicitudes HTTP mediante Dio.
- API: proporciona los datos remotos.

### Archivos y rutas

| Archivo o ruta | Función |
|---|---|
| `lib/main.dart` | Punto de entrada de la aplicación. |
| `lib/app/taskflow_app.dart` | Configuración y navegación. |
| `lib/core/` | Tema, configuración, preferencias y manejo de errores. |
| `lib/features/tasks/domain/task.dart` | Modelo de datos Task. |
| `lib/features/tasks/data/task_repository.dart` | Contrato del repositorio. |
| `lib/features/tasks/data/local_task_repository.dart` | Repositorio local. |
| `lib/features/tasks/data/remote_task_repository.dart` | Repositorio remoto. |
| `lib/features/tasks/data/task_api_service.dart` | Comunicación con la API. |
| `lib/features/tasks/presentation/tasks_view_model.dart` | Gestión del estado. |
| `lib/features/tasks/presentation/task_list_screen.dart` | Lista de tareas. |
| `lib/features/tasks/presentation/task_detail_screen.dart` | Detalle de una tarea. |
| `lib/features/tasks/presentation/task_form_screen.dart` | Formulario de tareas. |
| `lib/features/tasks/presentation/task_search_controls.dart` | Búsqueda y filtros. |
| `test/` | Pruebas automatizadas. |

Para comprender el proyecto, comenzar por `lib/main.dart`
y continuar con las capas de `lib/features/tasks/`.

## API y limitaciones

- API: JSONPlaceholder.
- URL base: https://jsonplaceholder.typicode.com
- Usuario de prueba: `userId = 2`.

### Endpoints

| Método | Endpoint | Operación |
|---|---|---|
| GET | `/todos?userId=2` | Listar tareas. |
| POST | `/todos` | Crear una tarea. |
| PATCH | `/todos/:id` | Actualizar una tarea. |
| DELETE | `/todos/:id` | Eliminar una tarea. |

### Campos JSON

- `userId`: identificador del usuario.
- `id`: identificador de la tarea.
- `title`: título de la tarea.
- `completed`: estado de finalización.

El campo `completed` se convierte en `isCompleted`.
La descripción y la prioridad se complementan desde
el modelo Task.

### Limitaciones

JSONPlaceholder simula las operaciones POST, PATCH y DELETE.
Los cambios se mantienen temporalmente en memoria y no
se almacenan permanentemente en el servidor.

Al consultar nuevamente la API, se recuperan los datos
originales. El cambio directo del estado de finalización
se realiza localmente.

## Pruebas

```shell
flutter analyze
flutter test
```

Resultados obtenidos:

- No issues found!
- +6: All tests passed!

## Capturas

### Lista

![Lista](docs/evidencias/sesion15/lista.png)

### Detalle

![Detalle](docs/evidencias/sesion15/detalle.png)

### Formulario

![Formulario](docs/evidencias/sesion15/formulario.png)

### Manejo de errores

![Manejo de errores](docs/evidencias/sesion15/error.png)
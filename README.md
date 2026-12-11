# LP_ESPOL_Eventos

Aplicación móvil para publicar, consultar, inscribirse y calificar los eventos y actividades de la ESPOL. Backend en Python con FastAPI y MySQL; frontend en Dart con Flutter.
Proyecto de Lenguajes de Programación, ESPOL, término 2026-II.

**Integrantes:** Kevin Morales · Kenny Chung · Miguel Medina

## Requisitos

- Python 3.12 o superior
- MySQL Server (cada integrante usa su MySQL local)
- Dependencias del backend: `pip install -r backend/requirements.txt` (FastAPI, Uvicorn y mysql-connector-python)
- Flutter SDK, canal stable (incluye Dart), para el frontend: [guía de instalación](https://docs.flutter.dev/get-started/install). Para probar en el navegador basta con tener Chrome; `flutter doctor` debe marcar "Chrome - develop for the web" con ✓.

## Configuración de la base de datos

La conexión se configura con variables de entorno. Si no se definen, se usan los valores por defecto (`localhost`, puerto `3306`, usuario `root`, sin clave, base `espol_eventos`).

| Variable | Valor por defecto |
|---|---|
| `DB_HOST` | `localhost` |
| `DB_PORT` | `3306` |
| `DB_USER` | `root` |
| `DB_PASSWORD` | (vacía) |
| `DB_NAME` | `espol_eventos` |

Para preparar MySQL en cada computadora (se hace una sola vez), desde la carpeta `backend/`:

```
# Linux / macOS
export DB_USER='espol'
export DB_PASSWORD='una_clave'

# Windows (PowerShell)
$env:DB_USER='espol'
$env:DB_PASSWORD='una_clave'

python preparar_base.py
```

El script pide la clave del usuario `root` de MySQL, crea la base `espol_eventos` y el usuario indicado. Las tablas (`eventos`, `inscripciones` y `calificaciones`) las crea automáticamente el servidor al iniciar.

## Ejecución del backend

Desde la carpeta `backend/`, con las mismas variables `DB_USER` y `DB_PASSWORD`:

```
pip install -r requirements.txt
python -m uvicorn main:app --reload
```

El servidor queda en `http://127.0.0.1:8000`. La documentación interactiva, generada automáticamente por FastAPI, está en `http://127.0.0.1:8000/docs`; desde ahí se prueba cada endpoint con **Try it out** y **Execute**.

## Ejecución del frontend

Desde la carpeta `frontend/`:

```
flutter pub get
flutter run -d chrome
```

Se abre la aplicación en Chrome. Con `r` en la terminal se recargan los cambios sin reiniciar. Para ver la app con tamaño de celular (por ejemplo, para las capturas), en Chrome presiona `F12` y luego `Ctrl+Shift+M`, y elige un modelo de teléfono.

En el Avance 2 el frontend trabaja con datos de prueba en memoria (no necesita el backend encendido). En el avance final los repositorios llamarán a la API REST.

## Avance 1: backend

Cada integrante implementó el backend de su módulo (lectura y escritura) siguiendo la arquitectura en capas de la propuesta.

| Módulo | Responsable | Endpoint | Descripción |
|---|---|---|---|
| Eventos | Kenny Chung | `POST /eventos` | Crear evento |
| Eventos | Kenny Chung | `GET /eventos?categoria=...` | Ver próximos eventos, con filtro opcional por categoría |
| Inscripciones | Kevin Morales | `POST /inscripciones` | Inscribirse a un evento |
| Inscripciones | Kevin Morales | `GET /inscripciones?correo=...` | Ver mis inscripciones |
| Calificaciones | Miguel Medina | `POST /calificaciones` | Calificar un evento ya realizado |
| Calificaciones | Miguel Medina | `GET /calificaciones/reporte?categoria=...` | Ver reporte de calificaciones |

Los errores se devuelven en español con su código HTTP: `400` (dato inválido), `404` (evento inexistente), `409` (correo duplicado o sin cupo) y `422` (datos faltantes).

### Ejemplo: inscripciones

```
POST /inscripciones
{
  "evento_id": 1,
  "nombre": "Kevin Morales",
  "correo": "kmorales@espol.edu.ec"
}
```

Respuesta `201`: confirma la inscripción y devuelve los cupos disponibles que quedan. El correo debe ser institucional (`usuario@espol.edu.ec`), el evento debe existir y no haberse realizado, debe haber cupos y el correo no puede estar ya inscrito en ese evento.

```
GET /inscripciones?correo=kmorales@espol.edu.ec
```

Respuesta `200`: eventos en los que está inscrito el correo, ordenados por fecha, indicando si cada uno es `próximo` o `realizado`.

## Avance 2: frontend

Cada integrante implementa las pantallas de su módulo en Flutter con el patrón MVVM (vista, ViewModel, repositorio y modelo), siguiendo el prototipo de la propuesta. En este avance los repositorios usan datos de prueba en memoria.

| Módulo | Responsable | Pantalla | Estado |
|---|---|---|---|
| Base común | Kenny Chung | Proyecto Flutter, navegación por pestañas y utilidades compartidas | hecho |
| Eventos | Kenny Chung | Crear evento (formulario con validaciones) | hecho |
| Eventos | Kenny Chung | Próximos eventos (lista con filtro por categoría y cupos) | hecho |
| Inscripciones | Kevin Morales | Detalle e inscripción | pendiente |
| Inscripciones | Kevin Morales | Mis inscripciones | pendiente |
| Calificaciones | Miguel Medina | Calificar evento | pendiente |
| Calificaciones | Miguel Medina | Reporte de calificaciones | pendiente |

Las pruebas de los ViewModels se ejecutan desde `frontend/` con `flutter test`.

## Estructura

- `backend/main.py`: punto de entrada de FastAPI; registra los routers y la configuración de CORS.
- `backend/base_datos.py`: conexión a MySQL y creación de las tablas.
- `backend/preparar_base.py`: crea la base de datos y el usuario de MySQL en cada computadora.
- `backend/validaciones.py`: validaciones compartidas (correo institucional).
- `backend/rutas/`: routers (controladores) que reciben la petición HTTP. Un archivo por módulo.
- `backend/servicios/`: reglas de negocio y validaciones. Un archivo por módulo.
- `backend/repositorios/`: acceso a datos (SQL). Un archivo por módulo.
- `frontend/lib/main.dart`: punto de entrada de Flutter; tema, textos en español y barra inferior con una pestaña por módulo.
- `frontend/lib/comun/`: utilidades compartidas (categorías, validación del correo institucional, formato de fechas).
- `frontend/lib/modelos/`: clases de datos, equivalentes al JSON de la API. Un archivo por módulo.
- `frontend/lib/repositorios/`: acceso a los datos (datos de prueba en el Avance 2). Un archivo por módulo.
- `frontend/lib/viewmodels/`: estado y validaciones de cada pantalla (`ChangeNotifier`). Uno por pantalla.
- `frontend/lib/vistas/`: pantallas. Una por requerimiento.
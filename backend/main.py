# Punto de entrada del backend de ESPOL Eventos (FastAPI + MySQL)
# Proyecto de Lenguajes de Programación 2026-II - ESPOL
# Integrantes: Kevin Morales, Kenny Chung, Miguel Medina
#
# Uso (desde la carpeta backend/):
#   pip install -r requirements.txt
#   uvicorn main:app --reload
#   Documentación interactiva (para las capturas): http://127.0.0.1:8000/docs
#
# Arquitectura en capas (ver Figura 1 de la propuesta):
#   rutas/          routers (controladores): reciben la petición HTTP
#   servicios/      reglas de negocio y validaciones
#   repositorios/   acceso a datos (SQL)
#
# Cada módulo tiene un archivo en cada capa y un solo dueño:
#   eventos        -> Kenny Chung
#   inscripciones  -> Kevin Morales
#   calificaciones -> Miguel Medina

from contextlib import asynccontextmanager

from fastapi import FastAPI
from fastapi.exceptions import RequestValidationError
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse

from base_datos import inicializar_base
from rutas import calificaciones, eventos, inscripciones


@asynccontextmanager
async def ciclo_de_vida(app: FastAPI):
    inicializar_base()
    yield


app = FastAPI(title='ESPOL Eventos', version='1.0', lifespan=ciclo_de_vida)

# CORS: necesario para que el frontend de Flutter (web) pueda llamar a la API.
app.add_middleware(
    CORSMiddleware,
    allow_origins=['*'],
    allow_methods=['*'],
    allow_headers=['*'],
)


@app.exception_handler(RequestValidationError)
async def error_validacion(request, exc):
    campos = ', '.join(str(e['loc'][-1]) for e in exc.errors())
    return JSONResponse(
        status_code=422,
        content={'detail': f"Datos inválidos o faltantes: {campos}."},
    )


app.include_router(eventos.router)
app.include_router(inscripciones.router)
app.include_router(calificaciones.router)


@app.get('/', tags=['General'])
def raiz():
    return {'mensaje': 'API de ESPOL Eventos funcionando.'}

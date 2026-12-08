# Autor: Kenny Chung
# Router del módulo de eventos.
#   - Crear evento (escritura):        POST /eventos
#   - Ver próximos eventos (lectura):  GET  /eventos?categoria=...

from datetime import date, time

from fastapi import APIRouter, Query
from pydantic import BaseModel

from servicios import eventos as servicio

router = APIRouter(prefix='/eventos', tags=['Eventos'])


class EventoEntrada(BaseModel):
    titulo: str
    descripcion: str
    categoria: str
    fecha: date  # formato AAAA-MM-DD
    hora: time  # formato HH:MM
    lugar: str
    cupo_maximo: int


@router.post('', status_code=201)
def crear_evento(datos: EventoEntrada):
    return servicio.crear_evento(
        datos.titulo,
        datos.descripcion,
        datos.categoria,
        datos.fecha,
        datos.hora,
        datos.lugar,
        datos.cupo_maximo,
    )


@router.get('')
def proximos_eventos(categoria: str | None = Query(None, description="Categoría (opcional)")):
    return servicio.listar_proximos(categoria)

# Autor: Miguel Medina
# Router del módulo de calificaciones.
#   - Calificar evento (escritura):             POST /calificaciones
#   - Ver reporte de calificaciones (lectura):  GET  /calificaciones/reporte?categoria=...

from fastapi import APIRouter, Query
from pydantic import BaseModel

from servicios import calificaciones as servicio

router = APIRouter(prefix='/calificaciones', tags=['Calificaciones'])


class CalificacionEntrada(BaseModel):
    evento_id: int
    correo: str
    puntuacion: int
    comentario: str | None = None


@router.post('', status_code=201)
def calificar_evento(datos: CalificacionEntrada):
    return servicio.calificar(datos.evento_id, datos.correo, datos.puntuacion, datos.comentario)


@router.get('/reporte')
def reporte_calificaciones(categoria: str | None = Query(None, description="Categoría (opcional)")):
    return servicio.reporte(categoria)

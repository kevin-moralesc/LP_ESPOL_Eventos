# Autor: Kevin Morales
# Router del módulo de inscripciones.
#   - Inscribirse a un evento (escritura): POST /inscripciones
#   - Ver mis inscripciones (lectura):     GET  /inscripciones?correo=...

from fastapi import APIRouter, Query
from pydantic import BaseModel

from servicios import inscripciones as servicio

router = APIRouter(prefix='/inscripciones', tags=['Inscripciones'])


class InscripcionEntrada(BaseModel):
    evento_id: int
    nombre: str
    correo: str


@router.post('', status_code=201)
def inscribirse(datos: InscripcionEntrada):
    return servicio.inscribir(datos.evento_id, datos.nombre, datos.correo)


@router.get('')
def mis_inscripciones(correo: str = Query(..., description="Correo institucional")):
    return servicio.mis_inscripciones(correo)

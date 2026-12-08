# Autor: Kenny Chung
# Servicio del módulo de eventos: reglas de negocio y validaciones.

from datetime import date, datetime

import mysql.connector
from fastapi import HTTPException

from base_datos import conexion
from repositorios import eventos as repositorio

# Largo máximo de cada texto según la tabla eventos.
LARGO_MAXIMO = {'titulo': 150, 'categoria': 50, 'lugar': 150}


def _limpiar_texto(valor, campo):
    """Quita espacios de los extremos y exige que el texto no quede vacío."""
    valor = (valor or '').strip()
    if not valor:
        raise HTTPException(status_code=400, detail=f"El campo '{campo}' es obligatorio.")
    maximo = LARGO_MAXIMO.get(campo)
    if maximo is not None and len(valor) > maximo:
        raise HTTPException(
            status_code=400,
            detail=f"El campo '{campo}' admite como máximo {maximo} caracteres.",
        )
    return valor


def crear_evento(titulo, descripcion, categoria, fecha, hora, lugar, cupo_maximo):
    """Publica un evento nuevo; sus cupos disponibles empiezan en el cupo máximo."""
    titulo = _limpiar_texto(titulo, 'titulo')
    descripcion = _limpiar_texto(descripcion, 'descripcion')
    categoria = _limpiar_texto(categoria, 'categoria')
    lugar = _limpiar_texto(lugar, 'lugar')

    if fecha < date.today():
        raise HTTPException(status_code=400, detail="La fecha del evento ya pasó.")
    if datetime.combine(fecha, hora) <= datetime.now():
        raise HTTPException(status_code=400, detail="La hora del evento ya pasó.")
    if cupo_maximo <= 0:
        raise HTTPException(status_code=400, detail="El cupo máximo debe ser mayor a 0.")

    try:
        with conexion() as cnx:
            cur = cnx.cursor(dictionary=True)
            try:
                evento_id = repositorio.insertar_evento(
                    cur, titulo, descripcion, categoria, fecha, hora, lugar, cupo_maximo
                )
                cnx.commit()
            except Exception:
                cnx.rollback()
                raise
    except mysql.connector.Error:
        raise HTTPException(status_code=500, detail="Error al acceder a la base de datos.")

    return {
        'mensaje': f"Evento '{titulo}' creado correctamente.",
        'id': evento_id,
        'cupos_disponibles': cupo_maximo,
    }


def listar_proximos(categoria=None):
    """Devuelve los eventos que aún no se realizan, con filtro opcional por categoría."""
    if categoria is not None:
        categoria = categoria.strip() or None  # categoría vacía = sin filtro

    try:
        with conexion() as cnx:
            cur = cnx.cursor(dictionary=True)
            filas = repositorio.listar_proximos(cur, categoria)
    except mysql.connector.Error:
        raise HTTPException(status_code=500, detail="Error al acceder a la base de datos.")
    return {'categoria': categoria, 'total': len(filas), 'eventos': filas}

# Autor: Miguel Medina
# Servicio del módulo de calificaciones: reglas de negocio y validaciones.

import mysql.connector
from fastapi import HTTPException

from base_datos import conexion
from repositorios import calificaciones as repositorio
from validaciones import validar_correo


def calificar(evento_id, correo, puntuacion, comentario):
    """Registra la calificación de un estudiante para un evento ya realizado."""
    if not 1 <= puntuacion <= 5:
        raise HTTPException(status_code=400, detail="La puntuación debe estar entre 1 y 5.")
    correo = validar_correo(correo)
    comentario = (comentario or '').strip() or None  # comentario opcional

    try:
        with conexion() as cnx:
            cur = cnx.cursor(dictionary=True)
            try:
                evento = repositorio.obtener_evento(cur, evento_id)
                if evento is None:
                    raise HTTPException(status_code=404, detail="El evento no existe.")
                if not evento['realizado']:
                    raise HTTPException(
                        status_code=400,
                        detail="El evento todavía no se realiza, aún no se puede calificar.",
                    )
                if repositorio.existe_calificacion(cur, evento_id, correo):
                    raise HTTPException(
                        status_code=409,
                        detail="Este correo ya calificó el evento.",
                    )

                calificacion_id = repositorio.insertar_calificacion(
                    cur, evento_id, correo, puntuacion, comentario
                )
                cnx.commit()
            except Exception:
                cnx.rollback()
                raise
    except mysql.connector.IntegrityError:
        # La restricción UNIQUE atrapa el caso de dos calificaciones simultáneas.
        raise HTTPException(status_code=409, detail="Este correo ya calificó el evento.")
    except mysql.connector.Error:
        raise HTTPException(status_code=500, detail="Error al acceder a la base de datos.")

    return {
        'mensaje': f"Calificación registrada para '{evento['titulo']}'.",
        'calificacion_id': calificacion_id,
        'puntuacion': puntuacion,
    }


def reporte(categoria=None):
    """Devuelve los eventos realizados con su promedio y número de calificaciones."""
    if categoria is not None:
        categoria = categoria.strip() or None  # categoría vacía = sin filtro

    try:
        with conexion() as cnx:
            cur = cnx.cursor(dictionary=True)
            filas = repositorio.listar_reporte(cur, categoria)
    except mysql.connector.Error:
        raise HTTPException(status_code=500, detail="Error al acceder a la base de datos.")

    for fila in filas:
        if fila['promedio'] is not None:
            fila['promedio'] = float(fila['promedio'])
    return {'categoria': categoria, 'total': len(filas), 'eventos': filas}

# Autor: Kevin Morales
# Servicio del módulo de inscripciones: reglas de negocio y validaciones.

import mysql.connector
from fastapi import HTTPException

from base_datos import conexion
from repositorios import inscripciones as repositorio
from validaciones import validar_correo


def inscribir(evento_id, nombre, correo):
    """Inscribe a un estudiante en un evento próximo y reduce el cupo en uno."""
    nombre = nombre.strip()
    if not nombre:
        raise HTTPException(status_code=400, detail="El nombre es obligatorio.")
    correo = validar_correo(correo)

    try:
        with conexion() as cnx:
            cur = cnx.cursor(dictionary=True)
            try:
                evento = repositorio.obtener_evento_para_inscripcion(cur, evento_id)
                if evento is None:
                    raise HTTPException(status_code=404, detail="El evento no existe.")
                if not evento['proximo']:
                    raise HTTPException(
                        status_code=400,
                        detail="El evento ya se realizó, no se admiten inscripciones.",
                    )
                if evento['cupos_disponibles'] <= 0:
                    raise HTTPException(
                        status_code=409,
                        detail="No quedan cupos disponibles para este evento.",
                    )
                if repositorio.existe_inscripcion(cur, evento_id, correo):
                    raise HTTPException(
                        status_code=409,
                        detail="Este correo ya está inscrito en el evento.",
                    )

                inscripcion_id = repositorio.insertar_inscripcion(cur, evento_id, nombre, correo)
                repositorio.reducir_cupo(cur, evento_id)
                cnx.commit()
            except Exception:
                cnx.rollback()
                raise
    except mysql.connector.IntegrityError:
        # La restricción UNIQUE atrapa el caso de dos inscripciones simultáneas.
        raise HTTPException(
            status_code=409,
            detail="Este correo ya está inscrito en el evento.",
        )
    except mysql.connector.Error:
        # También cubre el caso en que no se puede abrir la conexión a MySQL.
        raise HTTPException(status_code=500, detail="Error al acceder a la base de datos.")

    return {
        'mensaje': f"Inscripción exitosa en '{evento['titulo']}'.",
        'inscripcion_id': inscripcion_id,
        'cupos_disponibles': evento['cupos_disponibles'] - 1,
    }


def mis_inscripciones(correo):
    """Devuelve los eventos en los que está inscrito un correo, con su estado."""
    correo = validar_correo(correo)
    try:
        with conexion() as cnx:
            cur = cnx.cursor(dictionary=True)
            filas = repositorio.listar_por_correo(cur, correo)
    except mysql.connector.Error:
        raise HTTPException(status_code=500, detail="Error al acceder a la base de datos.")
    return {'correo': correo, 'total': len(filas), 'inscripciones': filas}

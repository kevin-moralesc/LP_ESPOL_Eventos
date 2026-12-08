# Autor: Kevin Morales
# Repositorio del módulo de inscripciones: acceso a datos (SQL).
# Recibe un cursor abierto por el servicio; no abre conexiones ni valida reglas.


def obtener_evento_para_inscripcion(cur, evento_id):
    # FOR UPDATE bloquea la fila hasta el commit, así dos personas no pueden
    # tomar el último cupo al mismo tiempo.
    cur.execute(
        """
        SELECT id, titulo, cupos_disponibles,
               TIMESTAMP(fecha, hora) > NOW() AS proximo
        FROM eventos
        WHERE id = %s
        FOR UPDATE
        """,
        (evento_id,),
    )
    return cur.fetchone()


def existe_inscripcion(cur, evento_id, correo):
    cur.execute(
        "SELECT 1 FROM inscripciones WHERE evento_id = %s AND correo = %s",
        (evento_id, correo),
    )
    return cur.fetchone() is not None


def insertar_inscripcion(cur, evento_id, nombre, correo):
    cur.execute(
        "INSERT INTO inscripciones (evento_id, nombre, correo) VALUES (%s, %s, %s)",
        (evento_id, nombre, correo),
    )
    return cur.lastrowid


def reducir_cupo(cur, evento_id):
    cur.execute(
        "UPDATE eventos SET cupos_disponibles = cupos_disponibles - 1 WHERE id = %s",
        (evento_id,),
    )


def listar_por_correo(cur, correo):
    cur.execute(
        """
        SELECT e.id AS evento_id,
               e.titulo,
               e.categoria,
               DATE_FORMAT(e.fecha, '%Y-%m-%d') AS fecha,
               TIME_FORMAT(e.hora, '%H:%i') AS hora,
               e.lugar,
               DATE_FORMAT(i.fecha_inscripcion, '%Y-%m-%d %H:%i') AS inscrito_el,
               IF(TIMESTAMP(e.fecha, e.hora) > NOW(), 'próximo', 'realizado') AS estado
        FROM inscripciones i
        JOIN eventos e ON e.id = i.evento_id
        WHERE i.correo = %s
        ORDER BY e.fecha, e.hora
        """,
        (correo,),
    )
    return cur.fetchall()

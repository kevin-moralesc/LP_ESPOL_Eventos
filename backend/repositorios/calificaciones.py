# Autor: Miguel Medina
# Repositorio del módulo de calificaciones: acceso a datos (SQL).
# Recibe un cursor abierto por el servicio; no abre conexiones ni valida reglas.


def obtener_evento(cur, evento_id):
    cur.execute(
        """
        SELECT id, titulo,
               TIMESTAMP(fecha, hora) <= NOW() AS realizado
        FROM eventos
        WHERE id = %s
        """,
        (evento_id,),
    )
    return cur.fetchone()


def existe_calificacion(cur, evento_id, correo):
    cur.execute(
        "SELECT 1 FROM calificaciones WHERE evento_id = %s AND correo = %s",
        (evento_id, correo),
    )
    return cur.fetchone() is not None


def insertar_calificacion(cur, evento_id, correo, puntuacion, comentario):
    cur.execute(
        """
        INSERT INTO calificaciones (evento_id, correo, puntuacion, comentario)
        VALUES (%s, %s, %s, %s)
        """,
        (evento_id, correo, puntuacion, comentario),
    )
    return cur.lastrowid


def listar_reporte(cur, categoria=None):
    # LEFT JOIN para que también salgan los eventos realizados sin calificaciones
    # (su promedio queda en NULL y, al ordenar de mayor a menor, quedan al final).
    sql = """
        SELECT e.id AS evento_id,
               e.titulo,
               e.categoria,
               DATE_FORMAT(e.fecha, '%Y-%m-%d') AS fecha,
               TIME_FORMAT(e.hora, '%H:%i') AS hora,
               e.lugar,
               ROUND(AVG(c.puntuacion), 2) AS promedio,
               COUNT(c.id) AS total_calificaciones
        FROM eventos e
        LEFT JOIN calificaciones c ON c.evento_id = e.id
        WHERE TIMESTAMP(e.fecha, e.hora) <= NOW()
    """
    parametros = []
    if categoria is not None:
        sql += " AND e.categoria = %s"
        parametros.append(categoria)
    sql += """
        GROUP BY e.id, e.titulo, e.categoria, e.fecha, e.hora, e.lugar
        ORDER BY promedio DESC, total_calificaciones DESC, e.fecha DESC
    """

    cur.execute(sql, tuple(parametros))
    return cur.fetchall()

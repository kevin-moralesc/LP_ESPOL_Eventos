# Autor: Kenny Chung
# Repositorio del módulo de eventos: acceso a datos (SQL).
# Recibe un cursor abierto por el servicio; no abre conexiones ni valida reglas.


def insertar_evento(cur, titulo, descripcion, categoria, fecha, hora, lugar, cupo_maximo):
    # Al crear el evento, cupos_disponibles empieza igual a cupo_maximo.
    cur.execute(
        """
        INSERT INTO eventos
            (titulo, descripcion, categoria, fecha, hora, lugar,
             cupo_maximo, cupos_disponibles)
        VALUES (%s, %s, %s, %s, %s, %s, %s, %s)
        """,
        (titulo, descripcion, categoria, fecha, hora, lugar, cupo_maximo, cupo_maximo),
    )
    return cur.lastrowid


def listar_proximos(cur, categoria=None):
    # Solo los eventos que todavía no se realizan, del más cercano al más lejano.
    sql = """
        SELECT id,
               titulo,
               descripcion,
               categoria,
               DATE_FORMAT(fecha, '%Y-%m-%d') AS fecha,
               TIME_FORMAT(hora, '%H:%i') AS hora,
               lugar,
               cupo_maximo,
               cupos_disponibles
        FROM eventos
        WHERE TIMESTAMP(fecha, hora) > NOW()
    """
    parametros = []
    if categoria is not None:
        sql += " AND categoria = %s"
        parametros.append(categoria)
    sql += " ORDER BY fecha, hora"

    cur.execute(sql, tuple(parametros))
    return cur.fetchall()

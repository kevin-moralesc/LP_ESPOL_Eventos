# Autor: Kenny Chung
# Repositorio del módulo de eventos: acceso a datos (SQL).
#
# INSTRUCCIONES (Kenny): borra estos comentarios cuando termines.
#   - Guíate por repositorios/inscripciones.py de Kevin: cada función recibe
#     un cursor abierto por el servicio y solo ejecuta SQL (no valida reglas
#     ni abre conexiones).
#   - Funciones que necesitas:
#       insertar_evento(cur, titulo, descripcion, categoria, fecha, hora,
#                       lugar, cupo_maximo)
#           Guarda cupos_disponibles = cupo_maximo (si no, nadie podrá
#           inscribirse). Devuelve cur.lastrowid.
#       listar_proximos(cur, categoria=None)
#           Solo eventos que aún no se realizan (TIMESTAMP(fecha, hora) > NOW()),
#           ordenados por fecha y hora, con filtro opcional por categoría.
#           Usa DATE_FORMAT / TIME_FORMAT para que fecha y hora salgan como
#           texto en el JSON. Incluye cupo_maximo y cupos_disponibles.

# Escribe tu código aquí.

# Autor: Kenny Chung
# Servicio del módulo de eventos: reglas de negocio y validaciones.
#
# INSTRUCCIONES (Kenny): borra estos comentarios cuando termines.
#   - Guíate por servicios/inscripciones.py de Kevin: abre la conexión con
#     `with conexion() as cnx:`, llama al repositorio, haz commit si
#     escribes y rollback si algo falla. Los errores van en español con
#     HTTPException(status_code=..., detail="...").
#   - Funciones que necesitas:
#       crear_evento(titulo, descripcion, categoria, fecha, hora, lugar,
#                    cupo_maximo)
#           Antes de guardar valida que no falte ningún dato (textos no
#           vacíos), que la fecha no haya pasado y que el cupo sea mayor a 0.
#       listar_proximos(categoria=None)
#           Devuelve los próximos eventos con sus cupos disponibles.

# Escribe tu código aquí.

# Autor: Miguel Medina
# Servicio del módulo de calificaciones: reglas de negocio y validaciones.
#
# INSTRUCCIONES (Miguel): borra estos comentarios cuando termines.
#   - Guíate por servicios/inscripciones.py de Kevin: abre la conexión con
#     `with conexion() as cnx:`, llama al repositorio, haz commit si
#     escribes y rollback si algo falla. Los errores van en español con
#     HTTPException(status_code=..., detail="...").
#   - Para el correo usa validar_correo() de validaciones.py.
#   - Funciones que necesitas:
#       calificar(evento_id, correo, puntuacion, comentario)
#           Antes de guardar valida que el evento exista y ya haya ocurrido,
#           que la puntuación esté entre 1 y 5 y que ese correo no haya
#           calificado ese evento antes.
#       reporte(categoria=None)
#           Devuelve el reporte de eventos realizados con promedio y número
#           de calificaciones.

# Escribe tu código aquí.

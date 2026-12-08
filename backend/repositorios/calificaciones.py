# Autor: Miguel Medina
# Repositorio del módulo de calificaciones: acceso a datos (SQL).
#
# INSTRUCCIONES (Miguel): borra estos comentarios cuando termines.
#   - Guíate por repositorios/inscripciones.py de Kevin: cada función recibe
#     un cursor abierto por el servicio y solo ejecuta SQL (no valida reglas
#     ni abre conexiones).
#   - Funciones que necesitas:
#       obtener_evento(cur, evento_id)
#           Trae el evento y si ya ocurrió (TIMESTAMP(fecha, hora) <= NOW()).
#       existe_calificacion(cur, evento_id, correo)
#       insertar_calificacion(cur, evento_id, correo, puntuacion, comentario)
#       reporte(cur, categoria=None)
#           Eventos ya realizados con promedio (ROUND(AVG(...), 1)) y número
#           de calificaciones, de mayor a menor promedio. Usa LEFT JOIN para
#           que también salgan los eventos sin calificaciones (cuida el caso
#           del promedio NULL). Filtro opcional por categoría.

# Escribe tu código aquí.

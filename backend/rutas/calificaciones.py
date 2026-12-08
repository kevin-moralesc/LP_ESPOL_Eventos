# Autor: Miguel Medina
# Router del módulo de calificaciones.
#   - Calificar evento (escritura):             POST /calificaciones
#   - Ver reporte de calificaciones (lectura):  GET  /calificaciones/reporte?categoria=...
#
# INSTRUCCIONES (Miguel): borra estos comentarios cuando termines.
#   - Guíate por rutas/inscripciones.py de Kevin: un modelo Pydantic para el
#     cuerpo del POST (evento_id, correo, puntuacion y comentario opcional)
#     y un endpoint por requerimiento que solo llama al servicio.
#   - Calificar responde 201. El filtro de categoría es un parámetro
#     opcional (Query) del GET.
#   - El router ya está creado y registrado en main.py: solo agrega tus
#     endpoints con @router.post(...) y @router.get(...).

from fastapi import APIRouter

router = APIRouter(prefix='/calificaciones', tags=['Calificaciones'])

# Escribe tu código aquí.

# Autor: Kenny Chung
# Router del módulo de eventos.
#   - Crear evento (escritura):        POST /eventos
#   - Ver próximos eventos (lectura):  GET  /eventos?categoria=...
#
# INSTRUCCIONES (Kenny): borra estos comentarios cuando termines.
#   - Guíate por rutas/inscripciones.py de Kevin: un modelo Pydantic para el
#     cuerpo del POST (título, descripción, categoría, fecha, hora, lugar y
#     cupo_maximo) y un endpoint por requerimiento que solo llama al servicio.
#   - Crear evento responde 201. El filtro de categoría es un parámetro
#     opcional (Query) del GET.
#   - El router ya está creado y registrado en main.py: solo agrega tus
#     endpoints con @router.post(...) y @router.get(...).

from fastapi import APIRouter

router = APIRouter(prefix='/eventos', tags=['Eventos'])

# Escribe tu código aquí.

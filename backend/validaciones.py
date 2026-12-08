# Validaciones compartidas por los tres módulos (base común del grupo).

import re

from fastapi import HTTPException

# Correo institucional: usuario@espol.edu.ec
CORREO_INSTITUCIONAL = re.compile(r'^[A-Za-z0-9._%+-]+@espol\.edu\.ec$')


def validar_correo(correo):
    """Devuelve el correo normalizado o lanza un error 400 en español."""
    correo = (correo or '').strip().lower()
    if not CORREO_INSTITUCIONAL.match(correo):
        raise HTTPException(
            status_code=400,
            detail="El correo debe ser institucional (usuario@espol.edu.ec).",
        )
    return correo

// Validaciones compartidas por los tres módulos (base común del grupo).
// Siguen las mismas reglas que backend/validaciones.py.

// Correo institucional: usuario@espol.edu.ec
final RegExp _correoInstitucional = RegExp(r'^[A-Za-z0-9._%+-]+@espol\.edu\.ec$');

/// Devuelve el mensaje de error en español, o null si el correo es válido.
String? validarCorreo(String? correo) {
  final valor = (correo ?? '').trim().toLowerCase();
  if (valor.isEmpty) {
    return 'El correo es obligatorio.';
  }
  if (!_correoInstitucional.hasMatch(valor)) {
    return 'El correo debe ser institucional (usuario@espol.edu.ec).';
  }
  return null;
}

/// Devuelve el mensaje de error si el texto está vacío, o null si tiene contenido.
String? validarObligatorio(String? valor, String mensaje) {
  return (valor ?? '').trim().isEmpty ? mensaje : null;
}

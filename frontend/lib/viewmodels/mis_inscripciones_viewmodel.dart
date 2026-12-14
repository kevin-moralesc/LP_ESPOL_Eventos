// Autor: Kevin Morales
// ViewModel de "Mis inscripciones" (lectura): valida el correo, pide la lista
// al repositorio y guarda el estado de carga. La vista solo muestra esto.

import 'package:flutter/foundation.dart';

import '../comun/validaciones.dart';
import '../modelos/inscripcion.dart';
import '../repositorios/inscripciones_repositorio.dart';

class MisInscripcionesViewModel extends ChangeNotifier {
  MisInscripcionesViewModel(this._repositorio);

  final InscripcionesRepositorio _repositorio;

  List<Inscripcion> _inscripciones = [];
  bool _cargando = false;
  bool _consultado = false; // true cuando ya se hizo al menos una consulta válida
  String? _errorCorreo;
  String? _error;

  List<Inscripcion> get inscripciones => _inscripciones;
  bool get cargando => _cargando;
  bool get consultado => _consultado;

  /// Error de validación del campo de correo.
  String? get errorCorreo => _errorCorreo;

  /// Error general (por ejemplo, si falla la carga).
  String? get error => _error;

  /// Valida el correo y, si es válido, carga sus inscripciones.
  Future<void> consultar(String correo) async {
    _error = null;
    _errorCorreo = validarCorreo(correo);
    if (_errorCorreo != null) {
      _inscripciones = [];
      _consultado = false;
      notifyListeners();
      return;
    }

    _cargando = true;
    notifyListeners();
    try {
      _inscripciones = await _repositorio.listarPorCorreo(correo);
      _consultado = true;
    } catch (_) {
      _error = 'No se pudieron cargar tus inscripciones. Intenta de nuevo.';
    } finally {
      _cargando = false;
      notifyListeners();
    }
  }
}

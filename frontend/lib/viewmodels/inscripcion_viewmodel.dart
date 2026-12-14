// Autor: Kevin Morales
// ViewModel de "Detalle e inscripción" (escritura): valida el formulario
// (nombre y correo) y pide al repositorio inscribir al estudiante.
//
// Las validaciones son las mismas del backend (servicios/inscripciones.py):
// nombre obligatorio, correo institucional, evento no realizado, que haya
// cupos y que el correo no esté ya inscrito. Los mensajes van en español.

import 'package:flutter/foundation.dart';

import '../comun/validaciones.dart';
import '../modelos/evento.dart';
import '../repositorios/inscripciones_repositorio.dart';

class InscripcionViewModel extends ChangeNotifier {
  InscripcionViewModel(this.evento, this._repositorio);

  final Evento evento;
  final InscripcionesRepositorio _repositorio;

  bool _guardando = false;
  bool _inscrito = false;
  String? _error;
  Map<String, String> _errores = {};

  bool get guardando => _guardando;
  bool get inscrito => _inscrito;

  /// Error general (cupos agotados, correo repetido, etc.).
  String? get error => _error;

  /// Error de cada campo: 'nombre' y 'correo'.
  Map<String, String> get errores => Map.unmodifiable(_errores);

  /// Cupos que quedan, ya descontando las inscripciones hechas en la app.
  int get cuposDisponibles => _repositorio.cuposRestantes(evento);
  bool get hayCupos => cuposDisponibles > 0;

  /// Devuelve los errores de los campos (vacío si todo está bien).
  Map<String, String> validar({required String nombre, required String correo}) {
    final errores = <String, String>{};
    final errorNombre = validarObligatorio(nombre, 'El nombre es obligatorio.');
    if (errorNombre != null) errores['nombre'] = errorNombre;
    final errorCorreo = validarCorreo(correo);
    if (errorCorreo != null) errores['correo'] = errorCorreo;
    return errores;
  }

  /// Valida y guarda la inscripción. Devuelve true si se inscribió.
  Future<bool> inscribir({required String nombre, required String correo}) async {
    if (_guardando || _inscrito) return false;

    _error = null;
    _errores = validar(nombre: nombre, correo: correo);
    if (_errores.isNotEmpty) {
      notifyListeners();
      return false;
    }

    _guardando = true;
    notifyListeners();
    try {
      await _repositorio.inscribir(evento: evento, nombre: nombre, correo: correo);
      _inscrito = true;
      return true;
    } on InscripcionError catch (e) {
      _error = e.mensaje;
      return false;
    } catch (_) {
      _error = 'No se pudo completar la inscripción. Intenta de nuevo.';
      return false;
    } finally {
      _guardando = false;
      notifyListeners();
    }
  }
}

// Autor: Miguel Medina
// ViewModel de "Calificar evento" (escritura): guarda la puntuación elegida,
// valida el formulario y pide al repositorio registrar la calificación.
//
// Las validaciones son las mismas del backend (servicios/calificaciones.py):
// puntuación de 1 a 5, correo institucional, evento existente y ya realizado,
// y que el correo no haya calificado antes el evento. El comentario es opcional.

import 'package:flutter/foundation.dart';

import '../comun/validaciones.dart';
import '../modelos/calificacion.dart';
import '../repositorios/calificaciones_repositorio.dart';

class CalificarViewModel extends ChangeNotifier {
  CalificarViewModel(this.evento, this._repositorio);

  final ReporteEvento evento;
  final CalificacionesRepositorio _repositorio;

  int? _puntuacion; // null = todavía no elige
  bool _guardando = false;
  bool _enviado = false;
  String? _error;
  Map<String, String> _errores = {};

  int? get puntuacion => _puntuacion;
  bool get guardando => _guardando;
  bool get enviado => _enviado;

  /// Error general (evento no realizado, correo repetido, etc.).
  String? get error => _error;

  /// Error de cada campo: 'puntuacion' y 'correo'.
  Map<String, String> get errores => Map.unmodifiable(_errores);

  /// Guarda las estrellas tocadas y borra el error de la puntuación.
  void elegirPuntuacion(int valor) {
    if (_guardando || _enviado) return;
    _puntuacion = valor;
    _errores = Map.of(_errores)..remove('puntuacion');
    notifyListeners();
  }

  /// Devuelve los errores de los campos (vacío si todo está bien).
  Map<String, String> validar({required int? puntuacion, required String correo}) {
    final errores = <String, String>{};
    if (puntuacion == null) {
      errores['puntuacion'] = 'Elige una puntuación de 1 a 5 estrellas.';
    } else if (puntuacion < 1 || puntuacion > 5) {
      errores['puntuacion'] = 'La puntuación debe estar entre 1 y 5.';
    }
    final errorCorreo = validarCorreo(correo);
    if (errorCorreo != null) errores['correo'] = errorCorreo;
    return errores;
  }

  /// Valida y guarda la calificación. Devuelve true si se registró.
  Future<bool> enviar({required String correo, String? comentario}) async {
    if (_guardando || _enviado) return false;

    _error = null;
    _errores = validar(puntuacion: _puntuacion, correo: correo);
    if (_errores.isNotEmpty) {
      notifyListeners();
      return false;
    }

    _guardando = true;
    notifyListeners();
    try {
      await _repositorio.calificar(
        eventoId: evento.eventoId,
        correo: correo,
        puntuacion: _puntuacion!,
        comentario: comentario,
      );
      _enviado = true;
      return true;
    } on CalificacionError catch (e) {
      _error = e.mensaje;
      return false;
    } catch (_) {
      _error = 'No se pudo registrar la calificación. Intenta de nuevo.';
      return false;
    } finally {
      _guardando = false;
      notifyListeners();
    }
  }
}

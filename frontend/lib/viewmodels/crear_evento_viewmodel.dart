// Autor: Kenny Chung
// ViewModel de "Crear evento" (escritura): guarda la categoría, la fecha y
// la hora elegidas, valida el formulario y pide al repositorio guardar.
//
// Las validaciones son las mismas del backend (servicios/eventos.py):
// ningún dato vacío, la fecha y la hora no pueden haber pasado y el cupo
// debe ser mayor a 0. Los mensajes van en español.

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart' show TimeOfDay;

import '../modelos/evento.dart';
import '../repositorios/eventos_repositorio.dart';

class CrearEventoViewModel extends ChangeNotifier {
  // `reloj` permite fijar la hora actual en las pruebas.
  CrearEventoViewModel(this._repositorio, {DateTime Function()? reloj})
      : _ahora = reloj ?? DateTime.now;

  final EventosRepositorio _repositorio;
  final DateTime Function() _ahora;

  // Largo máximo de cada texto según la tabla eventos del backend.
  static const int largoMaximoTitulo = 150;
  static const int largoMaximoLugar = 150;

  String? _categoria;
  DateTime? _fecha;
  TimeOfDay? _hora;
  bool _guardando = false;
  String? _error;
  Map<String, String> _errores = {};

  String? get categoria => _categoria;
  DateTime? get fecha => _fecha;
  TimeOfDay? get hora => _hora;
  bool get guardando => _guardando;

  /// Error general (por ejemplo, si no se pudo guardar).
  String? get error => _error;

  /// Error de cada campo: 'titulo', 'descripcion', 'categoria', 'fecha',
  /// 'hora', 'lugar' y 'cupo'.
  Map<String, String> get errores => Map.unmodifiable(_errores);

  DateTime? get _fechaHora {
    if (_fecha == null || _hora == null) return null;
    return DateTime(_fecha!.year, _fecha!.month, _fecha!.day, _hora!.hour, _hora!.minute);
  }

  void elegirCategoria(String? categoria) {
    _categoria = categoria;
    _errores.remove('categoria');
    notifyListeners();
  }

  void elegirFecha(DateTime fecha) {
    _fecha = DateTime(fecha.year, fecha.month, fecha.day);
    // La validez de la hora depende de la fecha, así que se limpian ambas.
    _errores.remove('fecha');
    _errores.remove('hora');
    notifyListeners();
  }

  void elegirHora(TimeOfDay hora) {
    _hora = hora;
    _errores.remove('hora');
    notifyListeners();
  }

  /// Quita el error de un campo cuando el usuario lo vuelve a editar.
  void limpiarError(String campo) {
    if (_errores.remove(campo) != null) {
      notifyListeners();
    }
  }

  /// Revisa todos los datos y devuelve los errores encontrados por campo
  /// (vacío si todo está bien).
  Map<String, String> validar({
    required String titulo,
    required String descripcion,
    required String lugar,
    required String cupo,
  }) {
    final errores = <String, String>{};

    void revisarTexto(String campo, String valor, String obligatorio, [int? maximo]) {
      final texto = valor.trim();
      if (texto.isEmpty) {
        errores[campo] = obligatorio;
      } else if (maximo != null && texto.length > maximo) {
        errores[campo] = 'Admite como máximo $maximo caracteres.';
      }
    }

    revisarTexto('titulo', titulo, 'El título es obligatorio.', largoMaximoTitulo);
    revisarTexto('descripcion', descripcion, 'La descripción es obligatoria.');
    revisarTexto('lugar', lugar, 'El lugar es obligatorio.', largoMaximoLugar);

    if (_categoria == null) {
      errores['categoria'] = 'Elige una categoría.';
    }

    final ahora = _ahora();
    final hoy = DateTime(ahora.year, ahora.month, ahora.day);
    if (_fecha == null) {
      errores['fecha'] = 'Elige la fecha del evento.';
    } else if (_fecha!.isBefore(hoy)) {
      errores['fecha'] = 'La fecha del evento ya pasó.';
    }

    if (_hora == null) {
      errores['hora'] = 'Elige la hora del evento.';
    } else if (!errores.containsKey('fecha') && !_fechaHora!.isAfter(ahora)) {
      errores['hora'] = 'La hora del evento ya pasó.';
    }

    final cupoTexto = cupo.trim();
    final cupoMaximo = int.tryParse(cupoTexto);
    if (cupoTexto.isEmpty) {
      errores['cupo'] = 'El cupo máximo es obligatorio.';
    } else if (cupoMaximo == null) {
      errores['cupo'] = 'El cupo máximo debe ser un número entero.';
    } else if (cupoMaximo <= 0) {
      errores['cupo'] = 'El cupo máximo debe ser mayor a 0.';
    }

    return errores;
  }

  /// Valida y, si todo está bien, guarda el evento. Devuelve el evento
  /// creado, o null si hubo errores (quedan en [errores] o en [error]).
  Future<Evento?> publicar({
    required String titulo,
    required String descripcion,
    required String lugar,
    required String cupo,
  }) async {
    _error = null;
    _errores = validar(titulo: titulo, descripcion: descripcion, lugar: lugar, cupo: cupo);
    if (_errores.isNotEmpty) {
      notifyListeners();
      return null;
    }

    _guardando = true;
    notifyListeners();
    try {
      return await _repositorio.crearEvento(
        titulo: titulo.trim(),
        descripcion: descripcion.trim(),
        categoria: _categoria!,
        fechaHora: _fechaHora!,
        lugar: lugar.trim(),
        cupoMaximo: int.parse(cupo.trim()),
      );
    } catch (_) {
      _error = 'No se pudo publicar el evento. Intenta de nuevo.';
      return null;
    } finally {
      _guardando = false;
      notifyListeners();
    }
  }
}

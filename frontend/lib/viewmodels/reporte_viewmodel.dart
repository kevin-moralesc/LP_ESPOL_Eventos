// Autor: Miguel Medina
// ViewModel de "Reporte de calificaciones" (lectura): guarda la lista de
// eventos realizados, la categoría elegida y el estado de carga.
// La vista solo muestra lo que hay aquí.

import 'package:flutter/foundation.dart';

import '../modelos/calificacion.dart';
import '../repositorios/calificaciones_repositorio.dart';

/// Texto de la tarjeta: "★ 4.5 · 18 calificaciones", "★ 4.0 · 1 calificación"
/// o "Sin calificaciones".
String resumenCalificaciones(double? promedio, int total) {
  if (promedio == null || total == 0) return 'Sin calificaciones';
  final palabra = total == 1 ? 'calificación' : 'calificaciones';
  return '★ ${promedio.toStringAsFixed(1)} · $total $palabra';
}

class ReporteViewModel extends ChangeNotifier {
  ReporteViewModel(this._repositorio);

  final CalificacionesRepositorio _repositorio;

  List<ReporteEvento> _eventos = [];
  String? _categoria; // null = todas las categorías
  bool _cargando = false;
  String? _error;

  List<ReporteEvento> get eventos => _eventos;
  String? get categoria => _categoria;
  bool get cargando => _cargando;
  String? get error => _error;

  /// Pide al repositorio el reporte de la categoría elegida.
  Future<void> cargar() async {
    _cargando = true;
    _error = null;
    notifyListeners();
    try {
      _eventos = await _repositorio.reporte(categoria: _categoria);
    } catch (_) {
      _error = 'No se pudo cargar el reporte. Intenta de nuevo.';
    } finally {
      _cargando = false;
      notifyListeners();
    }
  }

  /// Cambia el filtro (null = todas) y vuelve a cargar la lista.
  Future<void> filtrarPorCategoria(String? categoria) {
    _categoria = categoria;
    return cargar();
  }
}

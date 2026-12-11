// Autor: Kenny Chung
// ViewModel de "Próximos eventos" (lectura): guarda la lista, la categoría
// elegida y el estado de carga. La vista solo muestra lo que hay aquí.

import 'package:flutter/foundation.dart';

import '../modelos/evento.dart';
import '../repositorios/eventos_repositorio.dart';

class ProximosEventosViewModel extends ChangeNotifier {
  ProximosEventosViewModel(this._repositorio);

  final EventosRepositorio _repositorio;

  List<Evento> _eventos = [];
  String? _categoria; // null = todas las categorías
  bool _cargando = false;
  String? _error;

  List<Evento> get eventos => _eventos;
  String? get categoria => _categoria;
  bool get cargando => _cargando;
  String? get error => _error;

  /// Pide al repositorio los próximos eventos de la categoría elegida.
  Future<void> cargar() async {
    _cargando = true;
    _error = null;
    notifyListeners();
    try {
      _eventos = await _repositorio.listarProximos(categoria: _categoria);
    } catch (_) {
      _error = 'No se pudieron cargar los eventos. Intenta de nuevo.';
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

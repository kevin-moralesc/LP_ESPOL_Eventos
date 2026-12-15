// Autor: Miguel Medina
// Pruebas del ViewModel de "Reporte de calificaciones": orden, filtro por
// categoría, eventos futuros, texto de las tarjetas y estado de error.
// Ejecutar desde frontend/:  flutter test

import 'package:espol_eventos/modelos/calificacion.dart';
import 'package:espol_eventos/repositorios/calificaciones_repositorio.dart';
import 'package:espol_eventos/viewmodels/reporte_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';

/// Repositorio que siempre falla, para probar el mensaje de error.
class _RepositorioQueFalla extends CalificacionesRepositorio {
  @override
  Future<List<ReporteEvento>> reporte({String? categoria}) async {
    throw Exception('sin conexión');
  }
}

void main() {
  late CalificacionesRepositorio repositorio;

  setUp(() {
    repositorio = CalificacionesRepositorio();
  });

  test('ordena por promedio, luego por número de calificaciones; sin calificaciones al final',
      () async {
    final vm = ReporteViewModel(repositorio);
    await vm.cargar();

    // Hackathon 4.5 (18), Festival 4.5 (2), Torneo 4.0 (1), Conferencia sin notas.
    expect(vm.eventos.map((e) => e.eventoId).toList(), [7, 6, 8, 9]);
    expect(vm.eventos.first.promedio, 4.5);
    expect(vm.eventos.first.totalCalificaciones, 18);
    expect(vm.eventos.last.promedio, isNull);
    expect(vm.eventos.last.totalCalificaciones, 0);
    expect(vm.cargando, isFalse);
    expect(vm.error, isNull);
  });

  test('no muestra eventos que todavía no se realizan', () async {
    final vm = ReporteViewModel(repositorio);
    await vm.cargar();

    expect(vm.eventos.any((e) => e.eventoId == 10), isFalse);
    final ahora = DateTime.now();
    expect(vm.eventos.every((e) => !e.fechaHora.isAfter(ahora)), isTrue);
  });

  test('filtra por categoría y vuelve a todas con null', () async {
    final vm = ReporteViewModel(repositorio);

    await vm.filtrarPorCategoria('Académico');
    expect(vm.categoria, 'Académico');
    expect(vm.eventos.map((e) => e.eventoId).toList(), [7, 9]);
    expect(vm.eventos.every((e) => e.categoria == 'Académico'), isTrue);

    // Deportivo: el Torneo sí, la Carrera 5K (futura) no.
    await vm.filtrarPorCategoria('Deportivo');
    expect(vm.eventos.map((e) => e.eventoId).toList(), [8]);

    await vm.filtrarPorCategoria(null);
    expect(vm.eventos.length, 4);
  });

  test('muestra un mensaje si no se puede cargar el reporte', () async {
    final vm = ReporteViewModel(_RepositorioQueFalla());
    await vm.cargar();

    expect(vm.error, 'No se pudo cargar el reporte. Intenta de nuevo.');
    expect(vm.cargando, isFalse);
  });

  test('texto de la tarjeta en plural, singular y sin calificaciones', () {
    expect(resumenCalificaciones(4.5, 18), '★ 4.5 · 18 calificaciones');
    expect(resumenCalificaciones(4, 1), '★ 4.0 · 1 calificación');
    expect(resumenCalificaciones(null, 0), 'Sin calificaciones');
  });

  test('ReporteEvento.fromJson lee el JSON de la API', () {
    final fila = ReporteEvento.fromJson({
      'evento_id': 6,
      'titulo': 'Festival de danza',
      'categoria': 'Cultural',
      'fecha': '2026-12-09',
      'hora': '17:00',
      'lugar': 'Coliseo',
      'promedio': 4,
      'total_calificaciones': 2,
    });
    expect(fila.eventoId, 6);
    expect(fila.fechaHora, DateTime(2026, 12, 9, 17));
    expect(fila.promedio, 4.0);
    expect(fila.totalCalificaciones, 2);
  });
}

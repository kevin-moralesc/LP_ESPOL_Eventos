// Autor: Miguel Medina
// Pruebas del ViewModel de "Calificar evento": validaciones, reglas de
// negocio y que la calificación cambie el promedio del reporte.
// Ejecutar desde frontend/:  flutter test

import 'package:espol_eventos/modelos/calificacion.dart';
import 'package:espol_eventos/repositorios/calificaciones_repositorio.dart';
import 'package:espol_eventos/viewmodels/calificar_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';

/// Fila del reporte para abrir la pantalla de calificar.
ReporteEvento _evento({required int id, int dias = -5}) {
  return ReporteEvento(
    eventoId: id,
    titulo: 'Evento de prueba',
    categoria: 'Cultural',
    fechaHora: DateTime.now().add(Duration(days: dias)),
    lugar: 'Coliseo',
    promedio: null,
    totalCalificaciones: 0,
  );
}

Future<ReporteEvento> _filaDelReporte(CalificacionesRepositorio repo, int id) async {
  final filas = await repo.reporte();
  return filas.firstWhere((f) => f.eventoId == id);
}

void main() {
  late CalificacionesRepositorio repositorio;

  setUp(() {
    repositorio = CalificacionesRepositorio();
  });

  test('pide elegir una puntuación antes de enviar', () async {
    final vm = CalificarViewModel(_evento(id: 9), repositorio);
    final ok = await vm.enviar(correo: 'ana@espol.edu.ec');

    expect(ok, isFalse);
    expect(vm.errores['puntuacion'], 'Elige una puntuación de 1 a 5 estrellas.');
    expect(vm.enviado, isFalse);

    // Al tocar una estrella se borra el error.
    vm.elegirPuntuacion(4);
    expect(vm.puntuacion, 4);
    expect(vm.errores.containsKey('puntuacion'), isFalse);
  });

  test('valida el correo institucional; el comentario es opcional', () async {
    final vm = CalificarViewModel(_evento(id: 9), repositorio);
    vm.elegirPuntuacion(5);

    expect(await vm.enviar(correo: 'ana@gmail.com'), isFalse);
    expect(
      vm.errores['correo'],
      'El correo debe ser institucional (usuario@espol.edu.ec).',
    );
    expect(await vm.enviar(correo: '   '), isFalse);
    expect(vm.errores['correo'], 'El correo es obligatorio.');

    expect(vm.validar(puntuacion: 5, correo: 'ana@espol.edu.ec'), isEmpty);
    expect(vm.validar(puntuacion: 6, correo: 'ana@espol.edu.ec').keys, ['puntuacion']);
  });

  test('bloquea el correo que ya calificó el evento (sin importar mayúsculas)',
      () async {
    final vm = CalificarViewModel(_evento(id: 6), repositorio);
    vm.elegirPuntuacion(3);
    final ok = await vm.enviar(correo: '  ESTUDIANTE@espol.edu.ec ');

    expect(ok, isFalse);
    expect(vm.error, 'Este correo ya calificó el evento.');
    expect(vm.guardando, isFalse);
  });

  test('bloquea la calificación de un evento que todavía no se realiza', () async {
    final vm = CalificarViewModel(_evento(id: 10, dias: 4), repositorio);
    vm.elegirPuntuacion(5);
    final ok = await vm.enviar(correo: 'ana@espol.edu.ec');

    expect(ok, isFalse);
    expect(vm.error, 'El evento todavía no se realiza, aún no se puede calificar.');
  });

  test('bloquea la calificación de un evento que no existe', () async {
    final vm = CalificarViewModel(_evento(id: 999), repositorio);
    vm.elegirPuntuacion(5);
    final ok = await vm.enviar(correo: 'ana@espol.edu.ec');

    expect(ok, isFalse);
    expect(vm.error, 'El evento no existe.');
  });

  test('calificar actualiza el promedio y el total del reporte', () async {
    // Festival de danza: 5 y 4 -> 4.5 con 2 calificaciones.
    final antes = await _filaDelReporte(repositorio, 6);
    expect(antes.promedio, 4.5);
    expect(antes.totalCalificaciones, 2);

    final vm = CalificarViewModel(antes, repositorio);
    vm.elegirPuntuacion(3);
    final ok = await vm.enviar(correo: 'Pedro@espol.edu.ec', comentario: '   ');
    expect(ok, isTrue);
    expect(vm.enviado, isTrue);
    expect(vm.error, isNull);

    // 5 + 4 + 3 = 12 / 3 = 4.0
    final despues = await _filaDelReporte(repositorio, 6);
    expect(despues.promedio, 4.0);
    expect(despues.totalCalificaciones, 3);
  });

  test('el primer voto de un evento sin calificaciones le da promedio', () async {
    final vm = CalificarViewModel(_evento(id: 9), repositorio);
    vm.elegirPuntuacion(5);
    expect(await vm.enviar(correo: 'ana@espol.edu.ec'), isTrue);

    final fila = await _filaDelReporte(repositorio, 9);
    expect(fila.promedio, 5.0);
    expect(fila.totalCalificaciones, 1);
  });

  test('el repositorio guarda el correo limpio y el comentario vacío como null',
      () async {
    final calificacion = await repositorio.calificar(
      eventoId: 8,
      correo: ' Maria@ESPOL.edu.ec ',
      puntuacion: 2,
      comentario: '  ',
    );
    expect(calificacion.correo, 'maria@espol.edu.ec');
    expect(calificacion.toJson(), {
      'evento_id': 8,
      'correo': 'maria@espol.edu.ec',
      'puntuacion': 2,
      'comentario': null,
    });

    await expectLater(
      repositorio.calificar(eventoId: 8, correo: 'x@espol.edu.ec', puntuacion: 0),
      throwsA(
        isA<CalificacionError>().having(
          (e) => e.mensaje,
          'mensaje',
          'La puntuación debe estar entre 1 y 5.',
        ),
      ),
    );
  });
}

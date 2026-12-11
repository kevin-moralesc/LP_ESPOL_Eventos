// Autor: Kenny Chung
// Pruebas del ViewModel de "Crear evento": las validaciones del formulario.
// Ejecutar desde frontend/:  flutter test

import 'package:espol_eventos/repositorios/eventos_repositorio.dart';
import 'package:espol_eventos/viewmodels/crear_evento_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show TimeOfDay;

void main() {
  // Hora fija para que las pruebas no dependan del día en que se ejecutan.
  final ahora = DateTime(2026, 12, 12, 9, 0);

  late EventosRepositorio repositorio;
  late CrearEventoViewModel vm;

  setUp(() {
    repositorio = EventosRepositorio();
    vm = CrearEventoViewModel(repositorio, reloj: () => ahora);
  });

  /// Llena la categoría, fecha y hora con datos válidos.
  void elegirDatosValidos() {
    vm.elegirCategoria('Académico');
    vm.elegirFecha(DateTime(2026, 12, 20));
    vm.elegirHora(const TimeOfDay(hour: 10, minute: 0));
  }

  Map<String, String> validar({
    String titulo = 'Taller de Python',
    String descripcion = 'Introducción a Python.',
    String lugar = 'Aula 3',
    String cupo = '50',
  }) {
    return vm.validar(titulo: titulo, descripcion: descripcion, lugar: lugar, cupo: cupo);
  }

  test('con datos válidos no hay errores', () {
    elegirDatosValidos();
    expect(validar(), isEmpty);
  });

  test('exige todos los datos', () {
    final errores = validar(titulo: '  ', descripcion: '', lugar: '', cupo: '');
    expect(errores.keys, containsAll(
      ['titulo', 'descripcion', 'categoria', 'fecha', 'hora', 'lugar', 'cupo'],
    ));
    expect(errores['titulo'], 'El título es obligatorio.');
  });

  test('rechaza una fecha que ya pasó', () {
    elegirDatosValidos();
    vm.elegirFecha(DateTime(2026, 12, 11));
    expect(validar()['fecha'], 'La fecha del evento ya pasó.');
  });

  test('rechaza una hora que ya pasó el mismo día', () {
    elegirDatosValidos();
    vm.elegirFecha(DateTime(2026, 12, 12));
    vm.elegirHora(const TimeOfDay(hour: 8, minute: 30));
    expect(validar()['hora'], 'La hora del evento ya pasó.');
  });

  test('el cupo debe ser un entero mayor a 0', () {
    elegirDatosValidos();
    expect(validar(cupo: '0')['cupo'], 'El cupo máximo debe ser mayor a 0.');
    expect(validar(cupo: 'diez')['cupo'], 'El cupo máximo debe ser un número entero.');
  });

  test('rechaza un título de más de 150 caracteres', () {
    elegirDatosValidos();
    expect(validar(titulo: 'a' * 151)['titulo'], 'Admite como máximo 150 caracteres.');
  });

  test('publicar guarda el evento con los cupos disponibles iguales al cupo máximo', () async {
    elegirDatosValidos();
    final evento = await vm.publicar(
      titulo: ' Taller de Python ',
      descripcion: 'Introducción a Python.',
      lugar: 'Aula 3',
      cupo: '40',
    );
    expect(evento, isNotNull);
    expect(evento!.titulo, 'Taller de Python');
    expect(evento.cupoMaximo, 40);
    expect(evento.cuposDisponibles, 40);
    expect(evento.fechaHora, DateTime(2026, 12, 20, 10, 0));
  });

  test('publicar con errores no guarda nada', () async {
    final evento = await vm.publicar(titulo: '', descripcion: '', lugar: '', cupo: '');
    expect(evento, isNull);
    expect(vm.errores, isNotEmpty);
  });
}

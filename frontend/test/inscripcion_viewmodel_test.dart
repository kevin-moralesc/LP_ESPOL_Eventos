// Autor: Kevin Morales
// Pruebas del ViewModel de "Detalle e inscripción": validaciones y cupos.
// Ejecutar desde frontend/:  flutter test

import 'package:espol_eventos/modelos/evento.dart';
import 'package:espol_eventos/repositorios/inscripciones_repositorio.dart';
import 'package:espol_eventos/viewmodels/inscripcion_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';

Evento _evento({int cupos = 2, int dias = 3}) {
  return Evento(
    id: 50,
    titulo: 'Evento de prueba',
    descripcion: 'Descripción de prueba.',
    categoria: 'Académico',
    fechaHora: DateTime.now().add(Duration(days: dias)),
    lugar: 'Aula 1',
    cupoMaximo: 10,
    cuposDisponibles: cupos,
  );
}

void main() {
  late InscripcionesRepositorio repositorio;

  setUp(() {
    repositorio = InscripcionesRepositorio();
  });

  test('valida nombre obligatorio y correo institucional', () {
    final vm = InscripcionViewModel(_evento(), repositorio);
    final errores = vm.validar(nombre: '  ', correo: 'ana@gmail.com');
    expect(errores.containsKey('nombre'), isTrue);
    expect(errores.containsKey('correo'), isTrue);
    expect(vm.validar(nombre: 'Ana', correo: 'ana@espol.edu.ec'), isEmpty);
  });

  test('inscribirse reduce el cupo en uno', () async {
    final vm = InscripcionViewModel(_evento(cupos: 2), repositorio);
    final ok = await vm.inscribir(nombre: 'Ana', correo: 'ana@espol.edu.ec');
    expect(ok, isTrue);
    expect(vm.inscrito, isTrue);
    expect(vm.cuposDisponibles, 1);
  });

  test('bloquea el correo ya inscrito en el mismo evento', () async {
    final evento = _evento(cupos: 5);
    await InscripcionViewModel(evento, repositorio)
        .inscribir(nombre: 'Ana', correo: 'ana@espol.edu.ec');

    final segundo = InscripcionViewModel(evento, repositorio);
    final ok = await segundo.inscribir(nombre: 'Ana', correo: 'ANA@espol.edu.ec');
    expect(ok, isFalse);
    expect(segundo.error, 'Este correo ya está inscrito en el evento.');
  });

  test('bloquea la inscripción cuando no hay cupos', () async {
    final vm = InscripcionViewModel(_evento(cupos: 0), repositorio);
    final ok = await vm.inscribir(nombre: 'Ana', correo: 'ana@espol.edu.ec');
    expect(ok, isFalse);
    expect(vm.error, 'No quedan cupos disponibles para este evento.');
  });

  test('bloquea la inscripción en un evento ya realizado', () async {
    final vm = InscripcionViewModel(_evento(dias: -2), repositorio);
    final ok = await vm.inscribir(nombre: 'Ana', correo: 'ana@espol.edu.ec');
    expect(ok, isFalse);
    expect(vm.error, 'El evento ya se realizó, no se admiten inscripciones.');
  });
}

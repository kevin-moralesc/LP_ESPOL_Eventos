// Autor: Kevin Morales
// Pruebas del ViewModel de "Mis inscripciones": validación, orden y estado.
// Ejecutar desde frontend/:  flutter test

import 'package:espol_eventos/modelos/evento.dart';
import 'package:espol_eventos/repositorios/inscripciones_repositorio.dart';
import 'package:espol_eventos/viewmodels/mis_inscripciones_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late InscripcionesRepositorio repositorio;
  late MisInscripcionesViewModel vm;

  setUp(() {
    repositorio = InscripcionesRepositorio();
    vm = MisInscripcionesViewModel(repositorio);
  });

  test('un correo inválido muestra error y no consulta', () async {
    await vm.consultar('ana@gmail.com');
    expect(vm.errorCorreo, isNotNull);
    expect(vm.consultado, isFalse);
    expect(vm.inscripciones, isEmpty);
  });

  test('lista las inscripciones ordenadas por fecha, con su estado', () async {
    await vm.consultar(correoDePrueba);
    expect(vm.errorCorreo, isNull);
    expect(vm.inscripciones.length, 2);
    expect(vm.inscripciones.first.fechaHora.isBefore(vm.inscripciones.last.fechaHora), isTrue);
    expect(vm.inscripciones.first.esProximo, isFalse); // realizado
    expect(vm.inscripciones.last.esProximo, isTrue); // próximo
  });

  test('un correo sin inscripciones devuelve lista vacía', () async {
    await vm.consultar('nuevo@espol.edu.ec');
    expect(vm.consultado, isTrue);
    expect(vm.inscripciones, isEmpty);
  });

  test('una inscripción nueva aparece en la lista', () async {
    await repositorio.inscribir(
      evento: Evento(
        id: 77,
        titulo: 'Hackathon ESPOL',
        descripcion: '24 horas de programación.',
        categoria: 'Académico',
        fechaHora: DateTime.now().add(const Duration(days: 4)),
        lugar: 'FIEC',
        cupoMaximo: 30,
        cuposDisponibles: 30,
      ),
      nombre: 'Ana',
      correo: 'ana@espol.edu.ec',
    );
    await vm.consultar('ana@espol.edu.ec');
    expect(vm.inscripciones.single.titulo, 'Hackathon ESPOL');
  });
}

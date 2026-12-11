// Autor: Kenny Chung
// Pruebas del ViewModel de "Próximos eventos": orden por fecha y filtro.
// Ejecutar desde frontend/:  flutter test

import 'package:espol_eventos/repositorios/eventos_repositorio.dart';
import 'package:espol_eventos/viewmodels/proximos_eventos_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late EventosRepositorio repositorio;
  late ProximosEventosViewModel vm;

  setUp(() {
    repositorio = EventosRepositorio();
    vm = ProximosEventosViewModel(repositorio);
  });

  test('solo muestra eventos próximos, ordenados por fecha', () async {
    await vm.cargar();
    expect(vm.eventos, isNotEmpty);
    expect(vm.eventos.every((e) => e.esProximo), isTrue);
    for (var i = 1; i < vm.eventos.length; i++) {
      expect(vm.eventos[i - 1].fechaHora.isAfter(vm.eventos[i].fechaHora), isFalse);
    }
  });

  test('filtra por categoría y "Todos" quita el filtro', () async {
    await vm.filtrarPorCategoria('Deportivo');
    expect(vm.eventos, isNotEmpty);
    expect(vm.eventos.every((e) => e.categoria == 'Deportivo'), isTrue);

    final soloDeportivos = vm.eventos.length;
    await vm.filtrarPorCategoria(null);
    expect(vm.eventos.length, greaterThan(soloDeportivos));
  });

  test('un evento recién creado aparece en la lista', () async {
    await repositorio.crearEvento(
      titulo: 'Hackathon ESPOL',
      descripcion: '24 horas de programación.',
      categoria: 'Académico',
      fechaHora: DateTime.now().add(const Duration(days: 2)),
      lugar: 'FIEC',
      cupoMaximo: 30,
    );
    await vm.cargar();
    expect(vm.eventos.any((e) => e.titulo == 'Hackathon ESPOL'), isTrue);
  });
}

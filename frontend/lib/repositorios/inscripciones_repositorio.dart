// Autor: Kevin Morales
// Repositorio del módulo de inscripciones: acceso a los datos.
//
// Avance 2: trabaja con datos de prueba en memoria (no necesita el backend).
// Avance final: cada método se reemplaza por la llamada a la API REST
//   inscribir       -> POST /inscripciones
//   listarPorCorreo -> GET  /inscripciones?correo=...
// Los métodos ya devuelven Future, así los ViewModels y las vistas no cambian.

import '../modelos/evento.dart';
import '../modelos/inscripcion.dart';

/// Correo con inscripciones de prueba (una próxima y una ya realizada).
const String correoDePrueba = 'estudiante@espol.edu.ec';

/// Error de negocio con un mensaje en español (equivale a los 400/404/409
/// que devuelve el backend). La vista lo muestra tal cual.
class InscripcionError implements Exception {
  const InscripcionError(this.mensaje);

  final String mensaje;

  @override
  String toString() => mensaje;
}

class InscripcionesRepositorio {
  InscripcionesRepositorio() : _inscripciones = _datosDePrueba();

  /// Instancia compartida: la pantalla de detalle (donde se inscribe) y la de
  /// "Mis inscripciones" deben ver los mismos datos. Así no hace falta tocar
  /// main.dart ni los constructores de las vistas.
  static final InscripcionesRepositorio instancia = InscripcionesRepositorio();

  final List<Inscripcion> _inscripciones;

  // Cuántas inscripciones nuevas se hicieron por evento. Sirve para bajar el
  // cupo mostrado sin modificar el repositorio de eventos (de Kenny).
  final Map<int, int> _nuevasPorEvento = {};

  // Simula el tiempo de respuesta de la red.
  static const Duration _demora = Duration(milliseconds: 400);

  /// Cupos que quedan en el evento, descontando las inscripciones hechas aquí.
  int cuposRestantes(Evento evento) {
    return evento.cuposDisponibles - (_nuevasPorEvento[evento.id] ?? 0);
  }

  /// Inscribe a un estudiante en un evento. Aplica las mismas reglas que el
  /// backend: evento no realizado, con cupos y correo no repetido.
  Future<Inscripcion> inscribir({
    required Evento evento,
    required String nombre,
    required String correo,
  }) async {
    await Future.delayed(_demora);
    final correoLimpio = correo.trim().toLowerCase();

    if (!evento.esProximo) {
      throw const InscripcionError(
        'El evento ya se realizó, no se admiten inscripciones.',
      );
    }
    if (cuposRestantes(evento) <= 0) {
      throw const InscripcionError('No quedan cupos disponibles para este evento.');
    }
    final repetida = _inscripciones.any(
      (i) => i.eventoId == evento.id && i.correo == correoLimpio,
    );
    if (repetida) {
      throw const InscripcionError('Este correo ya está inscrito en el evento.');
    }

    final inscripcion = Inscripcion(
      eventoId: evento.id,
      titulo: evento.titulo,
      categoria: evento.categoria,
      fechaHora: evento.fechaHora,
      lugar: evento.lugar,
      inscritoEl: DateTime.now(),
      nombre: nombre.trim(),
      correo: correoLimpio,
    );
    _inscripciones.add(inscripcion);
    _nuevasPorEvento[evento.id] = (_nuevasPorEvento[evento.id] ?? 0) + 1;
    return inscripcion;
  }

  /// Inscripciones de un correo, ordenadas por la fecha del evento.
  Future<List<Inscripcion>> listarPorCorreo(String correo) async {
    await Future.delayed(_demora);
    final correoLimpio = correo.trim().toLowerCase();
    final lista = _inscripciones.where((i) => i.correo == correoLimpio).toList();
    lista.sort((a, b) => a.fechaHora.compareTo(b.fechaHora));
    return lista;
  }
}

/// Fecha relativa a hoy, para que los datos de prueba siempre tengan sentido.
DateTime _enDias(int dias, int hora, [int minuto = 0]) {
  final hoy = DateTime.now();
  return DateTime(hoy.year, hoy.month, hoy.day + dias, hora, minuto);
}

// Mismos eventos que los datos de prueba de eventos_repositorio.dart.
List<Inscripcion> _datosDePrueba() {
  return [
    Inscripcion(
      eventoId: 1,
      titulo: 'Taller de Python',
      categoria: 'Académico',
      fechaHora: _enDias(1, 10),
      lugar: 'Aula 3',
      inscritoEl: _enDias(-2, 9, 30),
      nombre: 'Estudiante de Prueba',
      correo: correoDePrueba,
    ),
    Inscripcion(
      eventoId: 6,
      titulo: 'Festival de danza',
      categoria: 'Cultural',
      fechaHora: _enDias(-5, 17),
      lugar: 'Coliseo',
      inscritoEl: _enDias(-10, 14),
      nombre: 'Estudiante de Prueba',
      correo: correoDePrueba,
    ),
  ];
}

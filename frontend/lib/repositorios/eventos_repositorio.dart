// Autor: Kenny Chung
// Repositorio del módulo de eventos: acceso a los datos.
//
// Avance 2: trabaja con datos de prueba en memoria (no necesita el backend).
// Avance final: cada método se reemplaza por la llamada a la API REST
//   crearEvento     -> POST /eventos
//   listarProximos  -> GET  /eventos?categoria=...
// Los métodos ya devuelven Future, así el ViewModel y la vista no cambian.

import '../modelos/evento.dart';

class EventosRepositorio {
  EventosRepositorio() : _eventos = _datosDePrueba();

  final List<Evento> _eventos;
  int _siguienteId = 100;

  // Simula el tiempo de respuesta de la red.
  static const Duration _demora = Duration(milliseconds: 400);

  /// Guarda un evento nuevo; sus cupos disponibles empiezan en el cupo máximo.
  Future<Evento> crearEvento({
    required String titulo,
    required String descripcion,
    required String categoria,
    required DateTime fechaHora,
    required String lugar,
    required int cupoMaximo,
  }) async {
    await Future.delayed(_demora);
    final evento = Evento(
      id: _siguienteId++,
      titulo: titulo,
      descripcion: descripcion,
      categoria: categoria,
      fechaHora: fechaHora,
      lugar: lugar,
      cupoMaximo: cupoMaximo,
      cuposDisponibles: cupoMaximo,
    );
    _eventos.add(evento);
    return evento;
  }

  /// Eventos que todavía no se realizan, del más cercano al más lejano,
  /// con filtro opcional por categoría (null = todas).
  Future<List<Evento>> listarProximos({String? categoria}) async {
    await Future.delayed(_demora);
    final proximos = _eventos
        .where((e) => e.esProximo)
        .where((e) => categoria == null || e.categoria == categoria)
        .toList();
    proximos.sort((a, b) => a.fechaHora.compareTo(b.fechaHora));
    return proximos;
  }
}

/// Fecha relativa a hoy, para que los datos de prueba siempre sean próximos.
DateTime _enDias(int dias, int hora, [int minuto = 0]) {
  final hoy = DateTime.now();
  return DateTime(hoy.year, hoy.month, hoy.day + dias, hora, minuto);
}

List<Evento> _datosDePrueba() {
  return [
    Evento(
      id: 1,
      titulo: 'Taller de Python',
      descripcion: 'Introducción a Python para estudiantes de primer año.',
      categoria: 'Académico',
      fechaHora: _enDias(1, 10),
      lugar: 'Aula 3',
      cupoMaximo: 50,
      cuposDisponibles: 12,
    ),
    Evento(
      id: 2,
      titulo: 'Torneo de ajedrez',
      descripcion: 'Torneo interfacultades por eliminación directa.',
      categoria: 'Deportivo',
      fechaHora: _enDias(3, 15),
      lugar: 'Coliseo',
      cupoMaximo: 32,
      cuposDisponibles: 5,
    ),
    Evento(
      id: 3,
      titulo: 'Feria de proyectos',
      descripcion: 'Exposición de los proyectos integradores del término.',
      categoria: 'Académico',
      fechaHora: _enDias(7, 9),
      lugar: 'FIEC',
      cupoMaximo: 120,
      cuposDisponibles: 80,
    ),
    Evento(
      id: 4,
      titulo: 'Charla de IA',
      descripcion: 'Aplicaciones de la inteligencia artificial en la industria.',
      categoria: 'Académico',
      fechaHora: _enDias(9, 11),
      lugar: 'Auditorio',
      cupoMaximo: 60,
      cuposDisponibles: 0,
    ),
    Evento(
      id: 5,
      titulo: 'Noche de música',
      descripcion: 'Presentación de los grupos musicales de la ESPOL.',
      categoria: 'Cultural',
      fechaHora: _enDias(12, 18, 30),
      lugar: 'Explanada central',
      cupoMaximo: 200,
      cuposDisponibles: 150,
    ),
    // Evento ya realizado: no debe aparecer en próximos eventos.
    Evento(
      id: 6,
      titulo: 'Festival de danza',
      descripcion: 'Muestra de danza folclórica.',
      categoria: 'Cultural',
      fechaHora: _enDias(-5, 17),
      lugar: 'Coliseo',
      cupoMaximo: 100,
      cuposDisponibles: 20,
    ),
  ];
}

// Autor: Kenny Chung
// Modelo del módulo de eventos. Equivale al JSON que devuelve la API:
//   GET /eventos -> {"id": 1, "titulo": "...", "descripcion": "...",
//                    "categoria": "...", "fecha": "2026-12-12", "hora": "10:00",
//                    "lugar": "...", "cupo_maximo": 50, "cupos_disponibles": 12}
//
// Lo usan también Kevin (detalle e inscripción) y Miguel (reporte).

import '../comun/formato.dart';

class Evento {
  const Evento({
    required this.id,
    required this.titulo,
    required this.descripcion,
    required this.categoria,
    required this.fechaHora,
    required this.lugar,
    required this.cupoMaximo,
    required this.cuposDisponibles,
  });

  final int id;
  final String titulo;
  final String descripcion;
  final String categoria;
  final DateTime fechaHora; // fecha y hora del evento juntas
  final String lugar;
  final int cupoMaximo;
  final int cuposDisponibles;

  /// Crea el evento a partir del JSON de la API.
  factory Evento.fromJson(Map<String, dynamic> json) {
    return Evento(
      id: json['id'] as int,
      titulo: json['titulo'] as String,
      descripcion: json['descripcion'] as String,
      categoria: json['categoria'] as String,
      fechaHora: DateTime.parse('${json['fecha']}T${json['hora']}'),
      lugar: json['lugar'] as String,
      cupoMaximo: json['cupo_maximo'] as int,
      cuposDisponibles: json['cupos_disponibles'] as int,
    );
  }

  /// Cuerpo del POST /eventos (la API asigna el id y los cupos disponibles).
  Map<String, dynamic> toJson() {
    return {
      'titulo': titulo,
      'descripcion': descripcion,
      'categoria': categoria,
      'fecha': fechaApi(fechaHora),
      'hora': horaTexto(fechaHora.hour, fechaHora.minute),
      'lugar': lugar,
      'cupo_maximo': cupoMaximo,
    };
  }

  /// true si el evento todavía no se realiza.
  bool get esProximo => fechaHora.isAfter(DateTime.now());

  bool get tieneCupos => cuposDisponibles > 0;

  /// Copia del evento con otros cupos disponibles (por ejemplo, al inscribirse).
  Evento conCupos(int cupos) {
    return Evento(
      id: id,
      titulo: titulo,
      descripcion: descripcion,
      categoria: categoria,
      fechaHora: fechaHora,
      lugar: lugar,
      cupoMaximo: cupoMaximo,
      cuposDisponibles: cupos,
    );
  }
}

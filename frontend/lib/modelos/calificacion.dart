// Autor: Miguel Medina
// Modelos del módulo de calificaciones. Equivalen al JSON de la API:
//   POST /calificaciones -> {"evento_id": 6, "correo": "...", "puntuacion": 5,
//                            "comentario": "..."}
//   GET  /calificaciones/reporte -> {"eventos": [{"evento_id": 6, "titulo": "...",
//        "categoria": "...", "fecha": "2026-12-09", "hora": "17:00",
//        "lugar": "...", "promedio": 4.5, "total_calificaciones": 2}, ...]}

/// Calificación de un estudiante para un evento ya realizado.
class Calificacion {
  const Calificacion({
    required this.eventoId,
    required this.correo,
    required this.puntuacion,
    this.comentario,
  });

  final int eventoId;
  final String correo;
  final int puntuacion; // de 1 a 5
  final String? comentario; // opcional

  /// Cuerpo del POST /calificaciones.
  Map<String, dynamic> toJson() {
    return {
      'evento_id': eventoId,
      'correo': correo,
      'puntuacion': puntuacion,
      'comentario': comentario,
    };
  }
}

/// Una fila del reporte: evento realizado con su promedio y número de
/// calificaciones.
class ReporteEvento {
  const ReporteEvento({
    required this.eventoId,
    required this.titulo,
    required this.categoria,
    required this.fechaHora,
    required this.lugar,
    required this.promedio,
    required this.totalCalificaciones,
  });

  final int eventoId;
  final String titulo;
  final String categoria;
  final DateTime fechaHora; // fecha y hora del evento juntas
  final String lugar;
  final double? promedio; // null si todavía no tiene calificaciones
  final int totalCalificaciones;

  /// Crea la fila a partir del JSON de la API.
  factory ReporteEvento.fromJson(Map<String, dynamic> json) {
    return ReporteEvento(
      eventoId: json['evento_id'] as int,
      titulo: json['titulo'] as String,
      categoria: json['categoria'] as String,
      fechaHora: DateTime.parse('${json['fecha']}T${json['hora']}'),
      lugar: json['lugar'] as String,
      // La API puede mandar 4 o 4.5: se acepta cualquier número.
      promedio: (json['promedio'] as num?)?.toDouble(),
      totalCalificaciones: json['total_calificaciones'] as int,
    );
  }
}

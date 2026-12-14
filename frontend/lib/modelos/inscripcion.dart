// Autor: Kevin Morales
// Modelo del módulo de inscripciones. Equivale a cada elemento del JSON que
// devuelve la API:
//   GET /inscripciones?correo=... ->
//     {"correo": "...", "total": 1, "inscripciones": [
//        {"evento_id": 1, "titulo": "...", "categoria": "...",
//         "fecha": "2026-12-12", "hora": "10:00", "lugar": "...",
//         "inscrito_el": "2026-12-10 09:30", "estado": "próximo"}]}

class Inscripcion {
  const Inscripcion({
    required this.eventoId,
    required this.titulo,
    required this.categoria,
    required this.fechaHora,
    required this.lugar,
    required this.inscritoEl,
    required this.nombre,
    required this.correo,
  });

  final int eventoId;
  final String titulo;
  final String categoria;
  final DateTime fechaHora; // fecha y hora del evento juntas
  final String lugar;
  final DateTime inscritoEl; // cuándo se inscribió el estudiante
  final String nombre;
  final String correo;

  /// Crea la inscripción a partir del JSON de la API. La API no repite el
  /// nombre ni el correo en cada elemento, por eso se reciben aparte.
  factory Inscripcion.fromJson(
    Map<String, dynamic> json, {
    String nombre = '',
    String correo = '',
  }) {
    return Inscripcion(
      eventoId: json['evento_id'] as int,
      titulo: json['titulo'] as String,
      categoria: json['categoria'] as String,
      fechaHora: DateTime.parse('${json['fecha']}T${json['hora']}'),
      lugar: json['lugar'] as String,
      inscritoEl: DateTime.parse(json['inscrito_el'] as String),
      nombre: nombre,
      correo: correo,
    );
  }

  /// true si el evento todavía no se realiza ("próximo"); si no, "realizado".
  bool get esProximo => fechaHora.isAfter(DateTime.now());
}

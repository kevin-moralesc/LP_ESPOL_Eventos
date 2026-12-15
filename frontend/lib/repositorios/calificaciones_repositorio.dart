// Autor: Miguel Medina
// Repositorio del módulo de calificaciones: acceso a los datos.
//
// Avance 2: trabaja con datos de prueba en memoria (no necesita el backend).
// Avance final: cada método se reemplaza por la llamada a la API REST
//   calificar -> POST /calificaciones
//   reporte   -> GET  /calificaciones/reporte?categoria=...
// Los métodos ya devuelven Future, así los ViewModels y las vistas no cambian.

import '../comun/validaciones.dart';
import '../modelos/calificacion.dart';

/// Error de negocio con un mensaje en español (equivale a los 400/404/409
/// que devuelve el backend). La vista lo muestra tal cual.
class CalificacionError implements Exception {
  const CalificacionError(this.mensaje);

  final String mensaje;

  @override
  String toString() => mensaje;
}

/// Datos mínimos de un evento que necesita este módulo.
class _EventoDePrueba {
  const _EventoDePrueba({
    required this.id,
    required this.titulo,
    required this.categoria,
    required this.fechaHora,
    required this.lugar,
  });

  final int id;
  final String titulo;
  final String categoria;
  final DateTime fechaHora;
  final String lugar;

  /// true si el evento ya se realizó (igual que en el backend: fecha <= ahora).
  bool get realizado => !fechaHora.isAfter(DateTime.now());
}

class CalificacionesRepositorio {
  CalificacionesRepositorio()
      : _eventos = _eventosDePrueba(),
        _calificaciones = _calificacionesDePrueba();

  /// Instancia compartida: el reporte y la pantalla de calificar deben ver los
  /// mismos datos. Así no hace falta tocar main.dart ni los constructores.
  static final CalificacionesRepositorio instancia = CalificacionesRepositorio();

  final List<_EventoDePrueba> _eventos;
  final List<Calificacion> _calificaciones;

  // Simula el tiempo de respuesta de la red.
  static const Duration _demora = Duration(milliseconds: 400);

  /// Registra la calificación de un evento. Aplica las mismas reglas que el
  /// backend (servicios/calificaciones.py), con los mismos mensajes.
  Future<Calificacion> calificar({
    required int eventoId,
    required String correo,
    required int puntuacion,
    String? comentario,
  }) async {
    await Future.delayed(_demora);

    if (puntuacion < 1 || puntuacion > 5) {
      throw const CalificacionError('La puntuación debe estar entre 1 y 5.');
    }
    final errorCorreo = validarCorreo(correo);
    if (errorCorreo != null) {
      throw CalificacionError(errorCorreo);
    }
    final correoLimpio = correo.trim().toLowerCase();

    final evento = _buscarEvento(eventoId);
    if (evento == null) {
      throw const CalificacionError('El evento no existe.');
    }
    if (!evento.realizado) {
      throw const CalificacionError(
        'El evento todavía no se realiza, aún no se puede calificar.',
      );
    }
    final repetida = _calificaciones.any(
      (c) => c.eventoId == eventoId && c.correo == correoLimpio,
    );
    if (repetida) {
      throw const CalificacionError('Este correo ya calificó el evento.');
    }

    final textoComentario = (comentario ?? '').trim();
    final calificacion = Calificacion(
      eventoId: eventoId,
      correo: correoLimpio,
      puntuacion: puntuacion,
      comentario: textoComentario.isEmpty ? null : textoComentario,
    );
    _calificaciones.add(calificacion);
    return calificacion;
  }

  /// Eventos ya realizados con su promedio y número de calificaciones, con
  /// filtro opcional por categoría (null = todas). Orden: promedio de mayor a
  /// menor, luego más calificaciones, luego fecha más reciente; los eventos
  /// sin calificaciones van al final.
  Future<List<ReporteEvento>> reporte({String? categoria}) async {
    await Future.delayed(_demora);
    final filtro = (categoria ?? '').trim();

    final filas = _eventos
        .where((e) => e.realizado)
        .where((e) => filtro.isEmpty || e.categoria == filtro)
        .map(_filaDelReporte)
        .toList();
    filas.sort(_compararFilas);
    return filas;
  }

  _EventoDePrueba? _buscarEvento(int id) {
    for (final evento in _eventos) {
      if (evento.id == id) return evento;
    }
    return null;
  }

  /// Calcula el promedio y el total a partir de las calificaciones guardadas.
  ReporteEvento _filaDelReporte(_EventoDePrueba evento) {
    final puntuaciones = _calificaciones
        .where((c) => c.eventoId == evento.id)
        .map((c) => c.puntuacion)
        .toList();
    final total = puntuaciones.length;
    final promedio = total == 0
        ? null
        : _redondear(puntuaciones.reduce((a, b) => a + b) / total);

    return ReporteEvento(
      eventoId: evento.id,
      titulo: evento.titulo,
      categoria: evento.categoria,
      fechaHora: evento.fechaHora,
      lugar: evento.lugar,
      promedio: promedio,
      totalCalificaciones: total,
    );
  }
}

/// Dos decimales, como ROUND(AVG(...), 2) en el backend.
double _redondear(double valor) => (valor * 100).round() / 100;

/// Mismo orden que el ORDER BY del backend.
int _compararFilas(ReporteEvento a, ReporteEvento b) {
  if (a.promedio == null && b.promedio == null) {
    return b.fechaHora.compareTo(a.fechaHora);
  }
  if (a.promedio == null) return 1; // sin calificaciones al final
  if (b.promedio == null) return -1;

  final porPromedio = b.promedio!.compareTo(a.promedio!);
  if (porPromedio != 0) return porPromedio;
  final porTotal = b.totalCalificaciones.compareTo(a.totalCalificaciones);
  if (porTotal != 0) return porTotal;
  return b.fechaHora.compareTo(a.fechaHora);
}

/// Fecha relativa a hoy, para que los datos de prueba siempre tengan sentido.
DateTime _enDias(int dias, int hora, [int minuto = 0]) {
  final hoy = DateTime.now();
  return DateTime(hoy.year, hoy.month, hoy.day + dias, hora, minuto);
}

// El evento 6 es el mismo de eventos_repositorio.dart (Kenny); los demás usan
// ids desde el 7 para no chocar con los datos del grupo.
List<_EventoDePrueba> _eventosDePrueba() {
  return [
    _EventoDePrueba(
      id: 6,
      titulo: 'Festival de danza',
      categoria: 'Cultural',
      fechaHora: _enDias(-5, 17),
      lugar: 'Coliseo',
    ),
    _EventoDePrueba(
      id: 7,
      titulo: 'Hackathon ESPOL',
      categoria: 'Académico',
      fechaHora: _enDias(-10, 9),
      lugar: 'FIEC',
    ),
    _EventoDePrueba(
      id: 8,
      titulo: 'Torneo de vóley',
      categoria: 'Deportivo',
      fechaHora: _enDias(-3, 16),
      lugar: 'Cancha cubierta',
    ),
    _EventoDePrueba(
      id: 9,
      titulo: 'Conferencia de robótica',
      categoria: 'Académico',
      fechaHora: _enDias(-1, 10),
      lugar: 'Auditorio',
    ),
    // Evento futuro: no sale en el reporte ni se puede calificar.
    _EventoDePrueba(
      id: 10,
      titulo: 'Carrera 5K',
      categoria: 'Deportivo',
      fechaHora: _enDias(4, 7),
      lugar: 'Explanada central',
    ),
  ];
}

// Promedios resultantes: Hackathon 4.5 (18), Festival 4.5 (2), Torneo 4.0 (1)
// y Conferencia sin calificaciones.
List<Calificacion> _calificacionesDePrueba() {
  return [
    // Hackathon: 9 de 5 estrellas y 9 de 4 -> promedio 4.5 con 18.
    for (var i = 1; i <= 18; i++)
      Calificacion(
        eventoId: 7,
        correo: 'estudiante${i.toString().padLeft(2, '0')}@espol.edu.ec',
        puntuacion: i <= 9 ? 5 : 4,
      ),
    // Festival: el estudiante de prueba de inscripciones ya lo calificó.
    const Calificacion(
      eventoId: 6,
      correo: 'estudiante@espol.edu.ec',
      puntuacion: 5,
      comentario: 'Muy buena organización.',
    ),
    const Calificacion(eventoId: 6, correo: 'ana@espol.edu.ec', puntuacion: 4),
    const Calificacion(eventoId: 8, correo: 'luis@espol.edu.ec', puntuacion: 4),
  ];
}

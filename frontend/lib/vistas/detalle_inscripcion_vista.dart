// Autor: Kevin Morales
// Vista "Detalle e inscripción" (escritura).
//
// INSTRUCCIONES (Kevin): borra estos comentarios cuando termines.
//   - Esta pantalla se abre al tocar un evento en "Próximos eventos" (Kenny)
//     y recibe ese Evento (modelos/evento.dart): no cambies el constructor.
//   - Muestra los datos del evento y sus cupos, y un formulario con nombre
//     completo y correo institucional, más el botón "Inscribirme".
//   - En tu ViewModel valida: nombre obligatorio, correo institucional
//     (validarCorreo de comun/validaciones.dart), que haya cupos y que el
//     correo no esté ya inscrito. Al inscribirse, el cupo baja en uno
//     (evento.conCupos(evento.cuposDisponibles - 1)).

import 'package:material_ui/material_ui.dart';

import '../comun/formato.dart';
import '../modelos/evento.dart';

class DetalleInscripcionVista extends StatelessWidget {
  const DetalleInscripcionVista({super.key, required this.evento});

  final Evento evento;

  @override
  Widget build(BuildContext context) {
    final fecha = evento.fechaHora;
    return Scaffold(
      appBar: AppBar(title: const Text('Detalle e inscripción')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(evento.titulo, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 4),
          Text(
            '${fechaCorta(fecha)} · ${horaTexto(fecha.hour, fecha.minute)} · '
            '${evento.lugar} · Cupos: ${evento.cuposDisponibles}',
          ),
          const SizedBox(height: 12),
          Text(evento.descripcion),
          const SizedBox(height: 32),
          const Text(
            'Formulario de inscripción pendiente.\nResponsable: Kevin Morales',
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

// Autor: Miguel Medina
// Vista "Calificar evento" (escritura).
// Se abre al tocar un evento en "Reporte de calificaciones" y recibe esa fila.
// Muestra el título y la fecha del evento, 5 estrellas para elegir la
// puntuación, el correo institucional, un comentario opcional y el botón
// "Enviar calificación".

import 'package:material_ui/material_ui.dart';

import '../comun/formato.dart';
import '../modelos/calificacion.dart';
import '../repositorios/calificaciones_repositorio.dart';
import '../viewmodels/calificar_viewmodel.dart';

class CalificarVista extends StatefulWidget {
  const CalificarVista({super.key, required this.evento});

  final ReporteEvento evento;

  @override
  State<CalificarVista> createState() => _CalificarVistaState();
}

class _CalificarVistaState extends State<CalificarVista> {
  late final CalificarViewModel _vm;
  final _correo = TextEditingController();
  final _comentario = TextEditingController();

  @override
  void initState() {
    super.initState();
    _vm = CalificarViewModel(widget.evento, CalificacionesRepositorio.instancia);
  }

  @override
  void dispose() {
    _vm.dispose();
    _correo.dispose();
    _comentario.dispose();
    super.dispose();
  }

  Future<void> _enviar() async {
    FocusScope.of(context).unfocus(); // cierra el teclado
    await _vm.enviar(correo: _correo.text, comentario: _comentario.text);
  }

  @override
  Widget build(BuildContext context) {
    final evento = widget.evento;
    final fecha = evento.fechaHora;

    return Scaffold(
      appBar: AppBar(title: const Text('Calificar evento')),
      body: ListenableBuilder(
        listenable: _vm,
        builder: (context, _) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(evento.titulo, style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 4),
              Text(
                '${fechaCorta(fecha)} · ${horaTexto(fecha.hour, fecha.minute)} · '
                '${evento.lugar}',
              ),
              const Divider(height: 32),
              if (_vm.enviado)
                _CalificacionEnviada(
                  titulo: evento.titulo,
                  puntuacion: _vm.puntuacion ?? 0,
                )
              else
                ..._formulario(context),
            ],
          );
        },
      ),
    );
  }

  /// Estrellas, correo, comentario, mensaje de error general y botón.
  List<Widget> _formulario(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final errorPuntuacion = _vm.errores['puntuacion'];
    return [
      Text('Tu puntuación', style: Theme.of(context).textTheme.titleSmall),
      const SizedBox(height: 4),
      _Estrellas(
        puntuacion: _vm.puntuacion ?? 0,
        alElegir: _vm.guardando ? null : _vm.elegirPuntuacion,
      ),
      if (errorPuntuacion != null)
        Text(
          errorPuntuacion,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: colores.error),
        ),
      const SizedBox(height: 16),
      TextField(
        controller: _correo,
        enabled: !_vm.guardando,
        keyboardType: TextInputType.emailAddress,
        decoration: InputDecoration(
          labelText: 'Correo institucional',
          hintText: 'usuario@espol.edu.ec',
          border: const OutlineInputBorder(),
          errorText: _vm.errores['correo'],
        ),
      ),
      const SizedBox(height: 16),
      TextField(
        controller: _comentario,
        enabled: !_vm.guardando,
        maxLines: 3,
        decoration: const InputDecoration(
          labelText: 'Comentario (opcional)',
          border: OutlineInputBorder(),
        ),
      ),
      if (_vm.error != null) ...[
        const SizedBox(height: 12),
        Text(_vm.error!, style: TextStyle(color: colores.error)),
      ],
      const SizedBox(height: 24),
      FilledButton(
        onPressed: _vm.guardando ? null : _enviar,
        child: _vm.guardando
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Text('Enviar calificación'),
      ),
    ];
  }
}

/// Cinco estrellas que se pueden tocar; se pintan hasta la elegida.
class _Estrellas extends StatelessWidget {
  const _Estrellas({required this.puntuacion, required this.alElegir});

  final int puntuacion; // 0 = ninguna elegida
  final ValueChanged<int>? alElegir; // null = desactivadas

  @override
  Widget build(BuildContext context) {
    const color = Color(0xFFFFB300); // ámbar
    return Row(
      children: [
        for (var valor = 1; valor <= 5; valor++)
          IconButton(
            tooltip: '$valor de 5',
            iconSize: 36,
            onPressed: alElegir == null ? null : () => alElegir!(valor),
            icon: Icon(
              valor <= puntuacion ? Icons.star : Icons.star_border,
              color: color,
            ),
          ),
      ],
    );
  }
}

/// Mensaje que reemplaza al formulario cuando la calificación se registró.
class _CalificacionEnviada extends StatelessWidget {
  const _CalificacionEnviada({required this.titulo, required this.puntuacion});

  final String titulo;
  final int puntuacion;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final estrellas = puntuacion == 1 ? 'estrella' : 'estrellas';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          color: colores.primaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(Icons.check_circle, color: colores.onPrimaryContainer),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    "Calificación registrada para '$titulo' ($puntuacion $estrellas).",
                    style: TextStyle(color: colores.onPrimaryContainer),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        OutlinedButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Volver al reporte'),
        ),
      ],
    );
  }
}

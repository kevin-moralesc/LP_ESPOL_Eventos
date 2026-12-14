// Autor: Kevin Morales
// Vista "Detalle e inscripción" (escritura).
// Se abre al tocar un evento en "Próximos eventos" (Kenny) y recibe ese Evento.
// Muestra los datos del evento y sus cupos, y un formulario con nombre
// completo y correo institucional más el botón "Inscribirme".

import 'package:material_ui/material_ui.dart';

import '../comun/formato.dart';
import '../modelos/evento.dart';
import '../repositorios/inscripciones_repositorio.dart';
import '../viewmodels/inscripcion_viewmodel.dart';

class DetalleInscripcionVista extends StatefulWidget {
  const DetalleInscripcionVista({super.key, required this.evento});

  final Evento evento;

  @override
  State<DetalleInscripcionVista> createState() => _DetalleInscripcionVistaState();
}

class _DetalleInscripcionVistaState extends State<DetalleInscripcionVista> {
  late final InscripcionViewModel _vm;
  final _nombre = TextEditingController();
  final _correo = TextEditingController();

  @override
  void initState() {
    super.initState();
    _vm = InscripcionViewModel(widget.evento, InscripcionesRepositorio.instancia);
  }

  @override
  void dispose() {
    _vm.dispose();
    _nombre.dispose();
    _correo.dispose();
    super.dispose();
  }

  Future<void> _inscribirme() async {
    FocusScope.of(context).unfocus(); // cierra el teclado
    await _vm.inscribir(nombre: _nombre.text, correo: _correo.text);
  }

  @override
  Widget build(BuildContext context) {
    final evento = widget.evento;
    final fecha = evento.fechaHora;
    final colores = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Detalle e inscripción')),
      body: ListenableBuilder(
        listenable: _vm,
        builder: (context, _) {
          final sinCupos = !_vm.hayCupos;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(evento.titulo, style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 4),
              Text(
                '${fechaCorta(fecha)} · ${horaTexto(fecha.hour, fecha.minute)} · '
                '${evento.lugar}',
              ),
              const SizedBox(height: 12),
              Text(evento.descripcion),
              const SizedBox(height: 12),
              Text(
                sinCupos
                    ? 'Sin cupos (0 / ${evento.cupoMaximo})'
                    : 'Cupos: ${_vm.cuposDisponibles} / ${evento.cupoMaximo}',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: sinCupos ? colores.error : null,
                    ),
              ),
              const Divider(height: 32),
              if (_vm.inscrito)
                _InscripcionExitosa(titulo: evento.titulo)
              else if (sinCupos)
                Text(
                  'Ya no quedan cupos para este evento.',
                  style: TextStyle(color: colores.error),
                )
              else
                ..._formulario(context),
            ],
          );
        },
      ),
    );
  }

  /// Campos de nombre y correo, mensaje de error general y botón.
  List<Widget> _formulario(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return [
      TextField(
        controller: _nombre,
        enabled: !_vm.guardando,
        textCapitalization: TextCapitalization.words,
        decoration: InputDecoration(
          labelText: 'Nombre completo',
          border: const OutlineInputBorder(),
          errorText: _vm.errores['nombre'],
        ),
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
      if (_vm.error != null) ...[
        const SizedBox(height: 12),
        Text(_vm.error!, style: TextStyle(color: colores.error)),
      ],
      const SizedBox(height: 24),
      FilledButton(
        onPressed: _vm.guardando ? null : _inscribirme,
        child: _vm.guardando
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Text('Inscribirme'),
      ),
    ];
  }
}

/// Mensaje que reemplaza al formulario cuando la inscripción fue exitosa.
class _InscripcionExitosa extends StatelessWidget {
  const _InscripcionExitosa({required this.titulo});

  final String titulo;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return Card(
      color: colores.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(Icons.check_circle, color: colores.onPrimaryContainer),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                "Inscripción exitosa en '$titulo'.",
                style: TextStyle(color: colores.onPrimaryContainer),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Autor: Kevin Morales
// Vista "Mis inscripciones" (lectura): campo de correo institucional y lista
// de los eventos en los que está inscrito, ordenada por fecha, indicando si
// cada uno es "Próximo" o "Realizado".

import 'package:material_ui/material_ui.dart';

import '../comun/categorias.dart';
import '../comun/formato.dart';
import '../modelos/inscripcion.dart';
import '../repositorios/inscripciones_repositorio.dart';
import '../viewmodels/mis_inscripciones_viewmodel.dart';

class MisInscripcionesVista extends StatefulWidget {
  const MisInscripcionesVista({super.key});

  @override
  State<MisInscripcionesVista> createState() => _MisInscripcionesVistaState();
}

class _MisInscripcionesVistaState extends State<MisInscripcionesVista> {
  late final MisInscripcionesViewModel _vm;
  final _correo = TextEditingController();

  @override
  void initState() {
    super.initState();
    _vm = MisInscripcionesViewModel(InscripcionesRepositorio.instancia);
  }

  @override
  void dispose() {
    _vm.dispose();
    _correo.dispose();
    super.dispose();
  }

  void _consultar() {
    FocusScope.of(context).unfocus(); // cierra el teclado
    _vm.consultar(_correo.text);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mis inscripciones')),
      body: ListenableBuilder(
        listenable: _vm,
        builder: (context, _) {
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: TextField(
                  controller: _correo,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => _consultar(),
                  decoration: InputDecoration(
                    labelText: 'Correo institucional',
                    hintText: 'usuario@espol.edu.ec',
                    border: const OutlineInputBorder(),
                    errorText: _vm.errorCorreo,
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.search),
                      tooltip: 'Consultar',
                      onPressed: _consultar,
                    ),
                  ),
                ),
              ),
              Expanded(child: _contenido()),
            ],
          );
        },
      ),
    );
  }

  Widget _contenido() {
    if (_vm.cargando) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_vm.error != null) {
      return _Mensaje(
        texto: _vm.error!,
        accion: TextButton(
          onPressed: _consultar,
          child: const Text('Reintentar'),
        ),
      );
    }
    if (!_vm.consultado) {
      return const _Mensaje(
        texto: 'Escribe tu correo institucional para ver tus inscripciones.',
      );
    }
    if (_vm.inscripciones.isEmpty) {
      return const _Mensaje(texto: 'Este correo no tiene inscripciones.');
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),
      itemCount: _vm.inscripciones.length,
      itemBuilder: (context, i) => _TarjetaInscripcion(inscripcion: _vm.inscripciones[i]),
    );
  }
}

/// Tarjeta: título, "12 dic · 10:00 · Aula 3" y estado "Próximo" / "Realizado".
class _TarjetaInscripcion extends StatelessWidget {
  const _TarjetaInscripcion({required this.inscripcion});

  final Inscripcion inscripcion;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final fecha = inscripcion.fechaHora;
    final proximo = inscripcion.esProximo;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: colores.primaryContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                iconoDeCategoria(inscripcion.categoria),
                color: colores.onPrimaryContainer,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    inscripcion.titulo,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${fechaCorta(fecha)} · ${horaTexto(fecha.hour, fecha.minute)}'
                    ' · ${inscripcion.lugar}',
                  ),
                ],
              ),
            ),
            Chip(
              label: Text(proximo ? 'Próximo' : 'Realizado'),
              visualDensity: VisualDensity.compact,
            ),
          ],
        ),
      ),
    );
  }
}

class _Mensaje extends StatelessWidget {
  const _Mensaje({required this.texto, this.accion});

  final String texto;
  final Widget? accion;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(texto, textAlign: TextAlign.center),
            ?accion,
          ],
        ),
      ),
    );
  }
}

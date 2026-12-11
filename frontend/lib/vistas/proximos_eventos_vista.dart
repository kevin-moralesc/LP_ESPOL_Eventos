// Autor: Kenny Chung
// Vista "Próximos eventos" (lectura): lista de los eventos que aún no se
// realizan, ordenados por fecha, con filtro por categoría y cupos disponibles.
// Al tocar un evento se abre la pantalla de detalle e inscripción (Kevin).

import 'package:material_ui/material_ui.dart';

import '../comun/categorias.dart';
import '../comun/formato.dart';
import '../modelos/evento.dart';
import '../repositorios/eventos_repositorio.dart';
import '../viewmodels/proximos_eventos_viewmodel.dart';
import 'crear_evento_vista.dart';
import 'detalle_inscripcion_vista.dart';

class ProximosEventosVista extends StatefulWidget {
  const ProximosEventosVista({super.key, required this.repositorio});

  final EventosRepositorio repositorio;

  @override
  State<ProximosEventosVista> createState() => _ProximosEventosVistaState();
}

class _ProximosEventosVistaState extends State<ProximosEventosVista> {
  late final ProximosEventosViewModel _vm;

  @override
  void initState() {
    super.initState();
    _vm = ProximosEventosViewModel(widget.repositorio);
    _vm.cargar();
  }

  @override
  void dispose() {
    _vm.dispose();
    super.dispose();
  }

  Future<void> _abrirCrearEvento() async {
    final creado = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => CrearEventoVista(repositorio: widget.repositorio),
      ),
    );
    if (creado == true) {
      await _vm.cargar();
    }
  }

  Future<void> _abrirDetalle(Evento evento) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => DetalleInscripcionVista(evento: evento)),
    );
    // Al volver se recarga, por si la inscripción cambió los cupos.
    await _vm.cargar();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Próximos eventos')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _abrirCrearEvento,
        icon: const Icon(Icons.add),
        label: const Text('Crear evento'),
      ),
      body: ListenableBuilder(
        listenable: _vm,
        builder: (context, _) {
          return Column(
            children: [
              _FiltroCategorias(
                seleccionada: _vm.categoria,
                alCambiar: _vm.filtrarPorCategoria,
              ),
              Expanded(child: _contenido()),
            ],
          );
        },
      ),
    );
  }

  Widget _contenido() {
    if (_vm.cargando && _vm.eventos.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_vm.error != null) {
      return _Mensaje(
        texto: _vm.error!,
        accion: TextButton(onPressed: _vm.cargar, child: const Text('Reintentar')),
      );
    }
    if (_vm.eventos.isEmpty) {
      return _Mensaje(
        texto: _vm.categoria == null
            ? 'No hay próximos eventos.'
            : 'No hay próximos eventos de la categoría ${_vm.categoria}.',
      );
    }
    return RefreshIndicator(
      onRefresh: _vm.cargar,
      child: ListView.builder(
        // Espacio al final para que el botón flotante no tape la última tarjeta.
        padding: const EdgeInsets.fromLTRB(12, 4, 12, 88),
        itemCount: _vm.eventos.length,
        itemBuilder: (context, i) {
          final evento = _vm.eventos[i];
          return _TarjetaEvento(evento: evento, alTocar: () => _abrirDetalle(evento));
        },
      ),
    );
  }
}

/// Fila de chips: "Todos" y una por categoría.
class _FiltroCategorias extends StatelessWidget {
  const _FiltroCategorias({required this.seleccionada, required this.alCambiar});

  final String? seleccionada;
  final ValueChanged<String?> alCambiar;

  @override
  Widget build(BuildContext context) {
    final opciones = <String?>[null, ...categorias];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          for (final opcion in opciones)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(opcion ?? 'Todos'),
                selected: seleccionada == opcion,
                onSelected: (_) => alCambiar(opcion),
              ),
            ),
        ],
      ),
    );
  }
}

/// Tarjeta del prototipo: título, "12 dic · 10:00 · Aula 3" y "Cupos: 12 / 50".
class _TarjetaEvento extends StatelessWidget {
  const _TarjetaEvento({required this.evento, required this.alTocar});

  final Evento evento;
  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final textos = Theme.of(context).textTheme;
    final fecha = evento.fechaHora;
    final sinCupos = !evento.tieneCupos;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: alTocar,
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
                  iconoDeCategoria(evento.categoria),
                  color: colores.onPrimaryContainer,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(evento.titulo, style: textos.titleMedium),
                    const SizedBox(height: 2),
                    Text(
                      '${fechaCorta(fecha)} · ${horaTexto(fecha.hour, fecha.minute)}'
                      ' · ${evento.lugar}',
                      style: textos.bodyMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      sinCupos
                          ? 'Sin cupos (0 / ${evento.cupoMaximo})'
                          : 'Cupos: ${evento.cuposDisponibles} / ${evento.cupoMaximo}',
                      style: textos.bodySmall?.copyWith(
                        color: sinCupos ? colores.error : colores.onSurfaceVariant,
                        fontWeight: sinCupos ? FontWeight.bold : null,
                      ),
                    ),
                  ],
                ),
              ),
              Chip(
                label: Text(evento.categoria),
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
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

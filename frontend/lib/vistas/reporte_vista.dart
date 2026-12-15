// Autor: Miguel Medina
// Vista "Reporte de calificaciones" (lectura): eventos ya realizados con su
// promedio y número de calificaciones ("★ 4.5 · 18 calificaciones"), de mayor
// a menor promedio, con filtro por categoría. Al tocar un evento se abre la
// pantalla "Calificar evento" y, al volver, se recarga la lista.

import 'package:material_ui/material_ui.dart';

import '../comun/categorias.dart';
import '../comun/formato.dart';
import '../modelos/calificacion.dart';
import '../repositorios/calificaciones_repositorio.dart';
import '../viewmodels/reporte_viewmodel.dart';
import 'calificar_vista.dart';

class ReporteVista extends StatefulWidget {
  const ReporteVista({super.key});

  @override
  State<ReporteVista> createState() => _ReporteVistaState();
}

class _ReporteVistaState extends State<ReporteVista> {
  late final ReporteViewModel _vm;

  @override
  void initState() {
    super.initState();
    _vm = ReporteViewModel(CalificacionesRepositorio.instancia);
    _vm.cargar();
  }

  @override
  void dispose() {
    _vm.dispose();
    super.dispose();
  }

  Future<void> _abrirCalificar(ReporteEvento evento) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => CalificarVista(evento: evento)),
    );
    // Al volver se recarga, por si la calificación cambió el promedio.
    await _vm.cargar();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Calificaciones')),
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
            ? 'Todavía no hay eventos realizados.'
            : 'No hay eventos realizados de la categoría ${_vm.categoria}.',
      );
    }
    return RefreshIndicator(
      onRefresh: _vm.cargar,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),
        itemCount: _vm.eventos.length,
        itemBuilder: (context, i) {
          final evento = _vm.eventos[i];
          return _TarjetaReporte(
            evento: evento,
            alTocar: () => _abrirCalificar(evento),
          );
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

/// Tarjeta del prototipo: título, "9 dic · 17:00 · Coliseo" y
/// "★ 4.5 · 18 calificaciones".
class _TarjetaReporte extends StatelessWidget {
  const _TarjetaReporte({required this.evento, required this.alTocar});

  final ReporteEvento evento;
  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final textos = Theme.of(context).textTheme;
    final fecha = evento.fechaHora;
    final sinCalificaciones = evento.promedio == null;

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
                      resumenCalificaciones(
                        evento.promedio,
                        evento.totalCalificaciones,
                      ),
                      style: textos.bodySmall?.copyWith(
                        color: sinCalificaciones
                            ? colores.onSurfaceVariant
                            : colores.primary,
                        fontWeight: sinCalificaciones ? null : FontWeight.bold,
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

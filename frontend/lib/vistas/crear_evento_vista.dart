// Autor: Kenny Chung
// Vista "Crear evento" (escritura): formulario con título, descripción,
// categoría, fecha, hora, lugar y cupo máximo. Las validaciones están en
// CrearEventoViewModel; la vista solo muestra los errores que este devuelve.

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../comun/categorias.dart';
import '../comun/formato.dart';
import '../repositorios/eventos_repositorio.dart';
import '../viewmodels/crear_evento_viewmodel.dart';

class CrearEventoVista extends StatefulWidget {
  const CrearEventoVista({super.key, required this.repositorio});

  final EventosRepositorio repositorio;

  @override
  State<CrearEventoVista> createState() => _CrearEventoVistaState();
}

class _CrearEventoVistaState extends State<CrearEventoVista> {
  late final CrearEventoViewModel _vm;
  final _titulo = TextEditingController();
  final _descripcion = TextEditingController();
  final _lugar = TextEditingController();
  final _cupo = TextEditingController();

  @override
  void initState() {
    super.initState();
    _vm = CrearEventoViewModel(widget.repositorio);
  }

  @override
  void dispose() {
    _vm.dispose();
    _titulo.dispose();
    _descripcion.dispose();
    _lugar.dispose();
    _cupo.dispose();
    super.dispose();
  }

  Future<void> _elegirFecha() async {
    final hoy = DateUtils.dateOnly(DateTime.now());
    final elegida = await showDatePicker(
      context: context,
      initialDate: _vm.fecha ?? hoy,
      firstDate: hoy,
      lastDate: hoy.add(const Duration(days: 730)),
    );
    if (elegida != null) _vm.elegirFecha(elegida);
  }

  Future<void> _elegirHora() async {
    final elegida = await showTimePicker(
      context: context,
      initialTime: _vm.hora ?? const TimeOfDay(hour: 10, minute: 0),
    );
    if (elegida != null) _vm.elegirHora(elegida);
  }

  Future<void> _publicar() async {
    FocusScope.of(context).unfocus();
    // Se guardan antes del await porque la pantalla se cierra al terminar.
    final mensajero = ScaffoldMessenger.of(context);
    final navegador = Navigator.of(context);

    final evento = await _vm.publicar(
      titulo: _titulo.text,
      descripcion: _descripcion.text,
      lugar: _lugar.text,
      cupo: _cupo.text,
    );
    if (evento == null) return;

    mensajero.showSnackBar(
      SnackBar(content: Text("Evento '${evento.titulo}' publicado correctamente.")),
    );
    navegador.pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Crear evento')),
      body: ListenableBuilder(
        listenable: _vm,
        builder: (context, _) {
          final errores = _vm.errores;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextField(
                controller: _titulo,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: 'Título',
                  hintText: 'Taller de Python',
                  errorText: errores['titulo'],
                ),
                onChanged: (_) => _vm.limpiarError('titulo'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _descripcion,
                minLines: 2,
                maxLines: 4,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: 'Descripción',
                  alignLabelWithHint: true,
                  errorText: errores['descripcion'],
                ),
                onChanged: (_) => _vm.limpiarError('descripcion'),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _vm.categoria,
                decoration: InputDecoration(
                  labelText: 'Categoría',
                  errorText: errores['categoria'],
                ),
                items: [
                  for (final categoria in categorias)
                    DropdownMenuItem(value: categoria, child: Text(categoria)),
                ],
                onChanged: _vm.elegirCategoria,
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _CampoSelector(
                      etiqueta: 'Fecha',
                      pista: 'dd/mm/aaaa',
                      valor: _vm.fecha == null ? null : fechaNumerica(_vm.fecha!),
                      icono: Icons.calendar_today,
                      error: errores['fecha'],
                      alTocar: _elegirFecha,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _CampoSelector(
                      etiqueta: 'Hora',
                      pista: 'hh:mm',
                      valor: _vm.hora == null
                          ? null
                          : horaTexto(_vm.hora!.hour, _vm.hora!.minute),
                      icono: Icons.schedule,
                      error: errores['hora'],
                      alTocar: _elegirHora,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _lugar,
                decoration: InputDecoration(
                  labelText: 'Lugar',
                  hintText: 'Aula / auditorio',
                  errorText: errores['lugar'],
                ),
                onChanged: (_) => _vm.limpiarError('lugar'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _cupo,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                  labelText: 'Cupo máximo',
                  hintText: '50',
                  errorText: errores['cupo'],
                ),
                onChanged: (_) => _vm.limpiarError('cupo'),
              ),
              const SizedBox(height: 24),
              if (_vm.error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    _vm.error!,
                    style: TextStyle(color: Theme.of(context).colorScheme.error),
                  ),
                ),
              FilledButton(
                onPressed: _vm.guardando ? null : _publicar,
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                child: _vm.guardando
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Publicar evento'),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Campo de solo lectura que abre un selector (de fecha o de hora) al tocarlo.
class _CampoSelector extends StatelessWidget {
  const _CampoSelector({
    required this.etiqueta,
    required this.pista,
    required this.valor,
    required this.icono,
    required this.error,
    required this.alTocar,
  });

  final String etiqueta;
  final String pista;
  final String? valor;
  final IconData icono;
  final String? error;
  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: alTocar,
      child: InputDecorator(
        isEmpty: valor == null,
        decoration: InputDecoration(
          labelText: etiqueta,
          hintText: pista,
          errorText: error,
          errorMaxLines: 2,
          suffixIcon: Icon(icono),
        ),
        child: Text(valor ?? ''),
      ),
    );
  }
}

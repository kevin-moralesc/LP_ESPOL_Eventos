// Pantalla de relleno (base común del grupo) para las pestañas que todavía
// no tienen su implementación. Cada integrante la reemplaza por su pantalla.

import 'package:material_ui/material_ui.dart';

class PantallaPendiente extends StatelessWidget {
  const PantallaPendiente({
    super.key,
    required this.titulo,
    required this.responsable,
  });

  final String titulo;
  final String responsable;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(titulo)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'Pantalla pendiente.\nResponsable: $responsable',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
      ),
    );
  }
}

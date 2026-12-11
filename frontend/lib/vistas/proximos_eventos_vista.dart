// Autor: Kenny Chung
// Vista "Próximos eventos" (lectura).

import 'package:material_ui/material_ui.dart';

import 'pantalla_pendiente.dart';

class ProximosEventosVista extends StatelessWidget {
  const ProximosEventosVista({super.key});

  @override
  Widget build(BuildContext context) {
    return const PantallaPendiente(
      titulo: 'Próximos eventos',
      responsable: 'Kenny Chung',
    );
  }
}

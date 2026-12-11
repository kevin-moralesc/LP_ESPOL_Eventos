// Autor: Miguel Medina
// Vista "Reporte de calificaciones" (lectura).
//
// INSTRUCCIONES (Miguel): borra estos comentarios cuando termines.
//   - Guíate por vistas/proximos_eventos_vista.dart (Kenny): la vista crea su
//     ViewModel y lo escucha con ListenableBuilder; el filtro por categoría
//     usa la lista de comun/categorias.dart.
//   - Archivos de tu módulo:
//       modelos/calificacion.dart
//       repositorios/calificaciones_repositorio.dart  (datos de prueba)
//       viewmodels/calificar_viewmodel.dart
//       viewmodels/reporte_viewmodel.dart
//       vistas/calificar_vista.dart
//       vistas/reporte_vista.dart                     (este archivo)
//   - Esta pantalla: eventos ya realizados con su promedio y número de
//     calificaciones ("★ 4.5 · 18 calificaciones"), de mayor a menor promedio,
//     con filtro por categoría. Al tocar un evento se abre calificar_vista.dart
//     (estrellas de 1 a 5, correo institucional y comentario opcional).

import 'package:material_ui/material_ui.dart';

import 'pantalla_pendiente.dart';

class ReporteVista extends StatelessWidget {
  const ReporteVista({super.key});

  @override
  Widget build(BuildContext context) {
    return const PantallaPendiente(
      titulo: 'Calificaciones',
      responsable: 'Miguel Medina',
    );
  }
}

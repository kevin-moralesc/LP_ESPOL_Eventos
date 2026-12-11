// Autor: Kevin Morales
// Vista "Mis inscripciones" (lectura).
//
// INSTRUCCIONES (Kevin): borra estos comentarios cuando termines.
//   - Guíate por vistas/proximos_eventos_vista.dart (Kenny): la vista crea su
//     ViewModel y lo escucha con ListenableBuilder.
//   - Archivos de tu módulo:
//       modelos/inscripcion.dart
//       repositorios/inscripciones_repositorio.dart   (datos de prueba)
//       viewmodels/inscripcion_viewmodel.dart
//       viewmodels/mis_inscripciones_viewmodel.dart
//       vistas/detalle_inscripcion_vista.dart         (ya existe, recibe el Evento)
//       vistas/mis_inscripciones_vista.dart           (este archivo)
//   - Esta pantalla: campo de correo institucional (usa validarCorreo de
//     comun/validaciones.dart) y lista de los eventos inscritos, ordenada por
//     fecha, indicando si cada uno es "próximo" o "realizado".

import 'package:material_ui/material_ui.dart';

import 'pantalla_pendiente.dart';

class MisInscripcionesVista extends StatelessWidget {
  const MisInscripcionesVista({super.key});

  @override
  Widget build(BuildContext context) {
    return const PantallaPendiente(
      titulo: 'Mis inscripciones',
      responsable: 'Kevin Morales',
    );
  }
}

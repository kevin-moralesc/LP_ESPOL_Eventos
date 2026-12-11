// Categorías de eventos (base común del grupo).
// Las usan el formulario de crear evento, el filtro de próximos eventos y el
// filtro del reporte de calificaciones. Si agregas una, avisa al grupo.

import 'package:material_ui/material_ui.dart';

const List<String> categorias = ['Académico', 'Deportivo', 'Cultural'];

/// Ícono que representa cada categoría en las tarjetas de eventos.
IconData iconoDeCategoria(String categoria) {
  switch (categoria) {
    case 'Académico':
      return Icons.school;
    case 'Deportivo':
      return Icons.sports_soccer;
    case 'Cultural':
      return Icons.theater_comedy;
    default:
      return Icons.event;
  }
}

// Punto de entrada del frontend de ESPOL Eventos (Flutter, patrón MVVM).
// Proyecto de Lenguajes de Programación 2026-II - ESPOL
// Integrantes: Kevin Morales, Kenny Chung, Miguel Medina
//
// Uso (desde la carpeta frontend/):
//   flutter pub get
//   flutter run -d chrome
//
// Arquitectura MVVM (ver Figura 1 de la propuesta):
//   lib/vistas/         pantallas (widgets); solo muestran el estado del ViewModel
//   lib/viewmodels/     estado de cada pantalla y validaciones (ChangeNotifier)
//   lib/repositorios/   acceso a los datos; en el Avance 2 son datos de prueba,
//                       en el avance final llaman a la API REST del backend
//   lib/modelos/        clases de datos (equivalen al JSON de la API)
//   lib/comun/          utilidades compartidas por los tres módulos
//
// Cada módulo tiene sus propios archivos en cada capa y un solo dueño:
//   eventos        -> Kenny Chung
//   inscripciones  -> Kevin Morales
//   calificaciones -> Miguel Medina

import 'package:material_ui/material_ui.dart';

import 'repositorios/eventos_repositorio.dart';
import 'vistas/mis_inscripciones_vista.dart';
import 'vistas/proximos_eventos_vista.dart';
import 'vistas/reporte_vista.dart';

void main() {
  runApp(const EspolEventosApp());
}

class EspolEventosApp extends StatelessWidget {
  const EspolEventosApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ESPOL Eventos',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF00447C)),
      ),
      // Textos de Flutter (selector de fecha, botones, etc.) en español.
      locale: const Locale('es'),
      supportedLocales: const [Locale('es')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: const PantallaInicio(),
    );
  }
}

/// Pantalla principal: una pestaña por módulo en la barra inferior.
class PantallaInicio extends StatefulWidget {
  const PantallaInicio({super.key});

  @override
  State<PantallaInicio> createState() => _PantallaInicioState();
}

class _PantallaInicioState extends State<PantallaInicio> {
  int _pestana = 0;

  // Repositorios compartidos: una sola instancia para que todas las pantallas
  // vean los mismos datos (por ejemplo, un evento recién creado).
  final _eventosRepositorio = EventosRepositorio();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // IndexedStack conserva el estado de cada pestaña al cambiar de una a otra.
      body: IndexedStack(
        index: _pestana,
        children: [
          ProximosEventosVista(repositorio: _eventosRepositorio), // Kenny
          const MisInscripcionesVista(), // Kevin
          const ReporteVista(), // Miguel
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _pestana,
        onDestinationSelected: (indice) => setState(() => _pestana = indice),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.event), label: 'Eventos'),
          NavigationDestination(
            icon: Icon(Icons.how_to_reg),
            label: 'Mis inscripciones',
          ),
          NavigationDestination(icon: Icon(Icons.star), label: 'Calificaciones'),
        ],
      ),
    );
  }
}

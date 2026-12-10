import 'package:flutter/material.dart';

import '../core/widgets/meta_u_logo.dart';
import '../screens/home_screen.dart';
import '../screens/cursos_screen.dart';
import '../screens/enrollment_screen.dart';
import '../screens/payments_screen.dart';
import '../screens/profile_screen.dart';
import '../services/dashboard_service.dart';
import '../services/expediente_service.dart';
import '../services/cursos_service.dart';
import '../services/matricula_service.dart';
import '../services/prematricula_service.dart';

class MobileLayout extends StatefulWidget {
  const MobileLayout({
    super.key,
    this.dashboardService,
    this.expedienteService,
    this.prematriculaService,
    this.matriculaService,
    this.coursesService,
    this.onLogout,
  });

  final DashboardService? dashboardService;
  final ExpedienteService? expedienteService;
  final PrematriculaService? prematriculaService;
  final MatriculaService? matriculaService;
  final CoursesService? coursesService;
  final Future<void> Function()? onLogout;

  @override
  State<MobileLayout> createState() => _MobileLayoutState();
}

class _MobileLayoutState extends State<MobileLayout> {
  int _selectedIndex = 0;
  int _enrollmentTab = 0;

  @override
  Widget build(BuildContext context) {
    final screens = [
      HomeScreen(
        dashboardService: widget.dashboardService,
        onNavigate: _handleHomeNavigation,
      ),
      CoursesScreen(coursesService: widget.coursesService),
      EnrollmentScreen(
        initialTab: _enrollmentTab,
        prematriculaService: widget.prematriculaService,
        matriculaService: widget.matriculaService,
      ),
      const PaymentsScreen(),
      ProfileScreen(
        onLogout: widget.onLogout,
        expedienteService: widget.expedienteService,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 72,
        titleSpacing: 16,
        title: const MetaULogo(),
      ),
      body: IndexedStack(index: _selectedIndex, children: screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        height: 76,
        onDestinationSelected: _selectTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Inicio',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book),
            label: 'Mis cursos',
          ),
          NavigationDestination(
            icon: Icon(Icons.assignment_outlined),
            selectedIcon: Icon(Icons.assignment),
            label: 'Matrícula',
          ),
          NavigationDestination(
            icon: Icon(Icons.payments_outlined),
            selectedIcon: Icon(Icons.payments),
            label: 'Pagos',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }

  void _selectTab(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _handleHomeNavigation(int target) {
    if (target == 5) {
      setState(() {
        _enrollmentTab = 1;
        _selectedIndex = 2;
      });
      return;
    }
    setState(() {
      _enrollmentTab = 0;
      _selectedIndex = target;
    });
  }
}

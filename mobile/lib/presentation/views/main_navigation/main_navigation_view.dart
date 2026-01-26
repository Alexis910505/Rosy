import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/services/storage_service.dart';
import '../home/home_view.dart';
import '../services/services_view.dart';
import '../appointments/appointments_view.dart';
import '../profile/profile_view.dart';

class MainNavigationView extends StatefulWidget {
  const MainNavigationView({super.key});

  @override
  State<MainNavigationView> createState() => _MainNavigationViewState();
}

class _MainNavigationViewState extends State<MainNavigationView> {
  int _currentIndex = 0;
  bool _isInitialized = false;
  String _appointmentsLabel = 'Mis Citas';
  
  @override
  void initState() {
    super.initState();
    _initializeIndex();
  }

  Future<void> _initializeIndex() async {
    final storageService = Get.find<StorageService>();
    final userRole = await storageService.getUserRole();
    
    print('🔐 MainNavigation - Rol del usuario: $userRole');
    
    // Para empleados, el "Inicio" (índice 0) mostrará el calendario directamente
    // Para clientes, el "Inicio" mostrará el contenido normal
    if (userRole == 'employee') {
      _currentIndex = 0; // Empleados van al Inicio, que mostrará el calendario
      _appointmentsLabel = 'Mi Agenda';
      print('🔐 MainNavigation - Empleado detectado, mostrando inicio (que contiene calendario)');
    } else {
      _currentIndex = 0; // Para clientes, mostrar el inicio normal
      _appointmentsLabel = 'Mis Citas';
      print('🔐 MainNavigation - Cliente detectado, mostrando inicio normal');
    }
    
    if (mounted) {
      setState(() {
        _isInitialized = true;
      });
    }
  }

  // Construir las pantallas dinámicamente para que se actualicen con el rol
  List<Widget> get _screens => [
    const HomeView(key: ValueKey('home')),
    const ServicesView(key: ValueKey('services')),
    const AppointmentsView(key: ValueKey('appointments')),
    const ProfileView(key: ValueKey('profile')),
  ];
  
  List<BottomNavigationBarItem> _buildNavigationItems() {
    final items = <BottomNavigationBarItem>[];
    
    // Inicio - visible para todos
    items.add(
      BottomNavigationBarItem(
        icon: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: _currentIndex == 0
                ? Colors.pink.shade50
                : Colors.transparent,
          ),
          child: Icon(
            _currentIndex == 0 ? Icons.home : Icons.home_outlined,
            size: 24,
          ),
        ),
        label: 'Inicio',
      ),
    );
    
    // Servicios - visible para todos
    items.add(
      BottomNavigationBarItem(
        icon: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: _currentIndex == 1
                ? Colors.pink.shade50
                : Colors.transparent,
          ),
          child: Icon(
            _currentIndex == 1 ? Icons.spa : Icons.spa_outlined,
            size: 24,
          ),
        ),
        label: 'Servicios',
      ),
    );
    
    // Citas/Agenda - visible para todos
    items.add(
      BottomNavigationBarItem(
        icon: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: _currentIndex == 2
                ? Colors.pink.shade50
                : Colors.transparent,
          ),
          child: Icon(
            _currentIndex == 2
                ? Icons.calendar_today
                : Icons.calendar_today_outlined,
            size: 24,
          ),
        ),
        label: _appointmentsLabel,
      ),
    );
    
    // Perfil - visible para todos
    items.add(
      BottomNavigationBarItem(
        icon: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: _currentIndex == 3
                ? Colors.pink.shade50
                : Colors.transparent,
          ),
          child: Icon(
            _currentIndex == 3 ? Icons.person : Icons.person_outline,
            size: 24,
          ),
        ),
        label: 'Perfil',
      ),
    );
    
    return items;
  }

  @override
  Widget build(BuildContext context) {
    // Mostrar loading mientras se inicializa
    if (!_isInitialized) {
      return Scaffold(
        body: Center(
          child: CircularProgressIndicator(
            color: Colors.pink.shade600,
          ),
        ),
      );
    }
    
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.pink.shade100.withValues(alpha: 0.3),
              blurRadius: 20,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          selectedItemColor: Colors.pink.shade600,
          unselectedItemColor: Colors.grey.shade400,
          selectedLabelStyle: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 12,
            color: Colors.pink.shade600,
          ),
          unselectedLabelStyle: const TextStyle(
            fontWeight: FontWeight.normal,
            fontSize: 12,
          ),
          elevation: 0,
          items: _buildNavigationItems(),
        ),
      ),
    );
  }
}

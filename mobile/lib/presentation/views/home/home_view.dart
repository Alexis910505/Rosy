// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../app/routes/app_routes.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/services/error_handler.dart';
import '../../controllers/profile/profile_controller.dart';
import '../../controllers/appointments/appointments_controller.dart';
import '../../../data/models/appointment/appointment.dart';
import '../../../data/models/service/service.dart';
import '../../../data/repositories/service_repository.dart';
import '../../../data/repositories/appointment_repository.dart';
import '../../../data/providers/api_client.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  String? _userRole;
  bool _isLoadingRole = true;
  DateTime _currentDateStart = DateTime.now();
  final bool _isMonthlyView = false; // false = vista semanal, true = vista mensual
  DateTime _currentMonth = DateTime(
      DateTime.now().year, DateTime.now().month, 1); // Para navegación mensual
  List<Map<String, dynamic>> _timeOffs = []; // Time-offs del empleado

  @override
  void initState() {
    super.initState();
    _loadUserRole();
  }

  Future<void> _loadUserRole() async {
    try {
      final storageService = Get.find<StorageService>();
      final role = await storageService.getUserRole();
      print('🔐 HomeView - Rol cargado desde Storage: $role');
      print('🔐 HomeView - Tipo de rol: ${role.runtimeType}');

      if (role == null) {
        print('⚠️ HomeView - El rol es null, intentando obtener de nuevo...');
        // Esperar un poco y volver a intentar
        await Future.delayed(const Duration(milliseconds: 500));
        final roleRetry = await storageService.getUserRole();
        print('🔐 HomeView - Rol en segundo intento: $roleRetry');
      }

      // Si es empleado, asegurar que el AppointmentsController esté inicializado
      if (role == 'employee') {
        print('✅ HomeView - EMPLEADO detectado, inicializando calendario');
        try {
          await _loadTimeOffs();
          if (!Get.isRegistered<AppointmentsController>()) {
            print(
                '🔐 HomeView - Inicializando AppointmentsController para empleado');
            Get.put(AppointmentsController(), permanent: false);
          } else {
            print('🔐 HomeView - AppointmentsController ya está registrado');
            // Asegurar que se carguen las citas
            final controller = Get.find<AppointmentsController>();
            if (controller.appointments.isEmpty &&
                !controller.isLoading.value) {
              print('🔐 HomeView - Cargando citas del empleado...');
              controller.loadAppointments();
            }
          }
        } catch (e) {
          print('❌ HomeView - Error al inicializar AppointmentsController: $e');
          print('❌ HomeView - Stack trace: ${StackTrace.current}');
        }
      } else {
        print('ℹ️ HomeView - Usuario NO es empleado (rol: $role)');
      }

      if (mounted) {
        setState(() {
          _userRole = role;
          _isLoadingRole = false;
          print(
              '🔐 HomeView - Estado actualizado: _userRole = $_userRole, _isLoadingRole = $_isLoadingRole');
        });
      }
    } catch (e) {
      print('❌ HomeView - Error al cargar rol: $e');
      if (mounted) {
        setState(() {
          _userRole = null;
          _isLoadingRole = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ProfileController>();

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.pink.shade50,
              Colors.purple.shade50,
              Colors.white,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // AppBar personalizado
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.pink.shade100.withValues(alpha: 0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Builder(
                      builder: (context) {
                        final isEmployee = _userRole == 'employee';
                        if (isEmployee) {
                          return Row(
                            children: [
                              Icon(
                                Icons.calendar_today,
                                color: Colors.pink.shade700,
                                size: 24,
                              ),
                              const SizedBox(width: 12),
                              Text(
                                'Mi Agenda',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.pink.shade700,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ],
                          );
                        }
                        return Obx(() {
                          final business = controller.business.value;
                          return Row(
                            children: [
                              // Logo de la agencia
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.grey.shade200,
                                  image: business?.logoUrl != null
                                      ? DecorationImage(
                                          image: NetworkImage(
                                            ApiConstants.getImageUrl(
                                                business!.logoUrl),
                                          ),
                                          fit: BoxFit.cover,
                                        )
                                      : null,
                                ),
                                child: business?.logoUrl == null
                                    ? Container(
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          gradient: LinearGradient(
                                            begin: Alignment.topLeft,
                                            end: Alignment.bottomRight,
                                            colors: [
                                              Colors.pink.shade300,
                                              Colors.purple.shade300,
                                            ],
                                          ),
                                        ),
                                        child: const Icon(
                                          Icons.spa,
                                          color: Colors.white,
                                          size: 24,
                                        ),
                                      )
                                    : null,
                              ),
                              const SizedBox(width: 12),
                              // Nombre de la agencia
                              Text(
                                business?.name ?? 'BeautyStyle',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.pink.shade700,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ],
                          );
                        });
                      },
                    ),
                    Builder(
                      builder: (context) {
                        final isEmployee = _userRole == 'employee';
                        return Row(
                          children: [
                            // Botón de refresh para empleados
                            if (isEmployee)
                              IconButton(
                                icon: Icon(Icons.refresh,
                                    color: Colors.pink.shade600),
                                onPressed: () {
                                  if (Get.isRegistered<
                                      AppointmentsController>()) {
                                    Get.find<AppointmentsController>()
                                        .refreshAppointments();
                                  }
                                },
                              ),
                            IconButton(
                              icon: Icon(Icons.logout,
                                  color: Colors.pink.shade600),
                              onPressed: () async {
                                final storage = Get.find<StorageService>();
                                await storage.clearAll();
                                Get.offAllNamed(AppRoutes.login);
                              },
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
              Expanded(
                child: _isLoadingRole
                    ? Center(
                        child: CircularProgressIndicator(
                          color: Colors.pink.shade600,
                        ),
                      )
                    : (_userRole == 'employee'
                        ? _buildEmployeeCalendar()
                        : _buildCustomerHome(context)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMenuCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required List<Color> gradient,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.pink.shade100,
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: gradient,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: gradient[0].withValues(alpha: 0.3),
                        blurRadius: 15,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Icon(
                    icon,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.pink.shade700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios,
                  color: Colors.pink.shade300,
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Vista de calendario tipo pizarra para empleados
  Widget _buildEmployeeCalendar() {
    print('🔐 HomeView - Construyendo calendario tipo pizarra de empleado');

    // Asegurar que el controlador esté inicializado
    AppointmentsController appointmentsController;
    try {
      appointmentsController = Get.find<AppointmentsController>();
      print('🔐 HomeView - AppointmentsController encontrado');
    } catch (e) {
      print(
          '⚠️ HomeView - AppointmentsController no encontrado, inicializando...');
      appointmentsController =
          Get.put(AppointmentsController(), permanent: false);
    }

    return Obx(() {
      if (appointmentsController.isLoading.value) {
        return Center(
          child: CircularProgressIndicator(
            color: Colors.pink.shade600,
          ),
        );
      }

      if (appointmentsController.error.value.isNotEmpty) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.error_outline,
                  size: 64,
                  color: Colors.red.shade300,
                ),
                const SizedBox(height: 16),
                Text(
                  appointmentsController.error.value,
                  style: TextStyle(
                    color: Colors.red.shade700,
                    fontSize: 16,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: appointmentsController.loadAppointments,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Reintentar'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.pink.shade600,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }

      // Filtrar citas: mostrar confirmadas, pending, completed y time-offs (vacation, break, unavailable), excluir canceladas
      final filteredAppointments =
          appointmentsController.appointments.where((apt) {
        final status = apt.status.toLowerCase();
        return status != 'cancelled';
      }).toList();

      // Mostrar qué citas hay para HOY
      final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
      final todayAppointments =
          filteredAppointments.where((apt) => apt.date == today).toList();
      if (todayAppointments.isNotEmpty) {
        print('\n📆 CITAS PARA HOY ($today):');
        print('═══════════════════════════════════════════');
        for (var apt in todayAppointments) {
          final userName =
              apt.user is Map ? (apt.user as Map)['name'] : 'Cliente';
          print('  - Cita: $userName');
          print('    Horario: ${apt.startTime} - ${apt.endTime}');
          print('    Estado: ${apt.status}');
        }
        print('═══════════════════════════════════════════\n');
      } else {
        print('\n📆 HOY ($today): No hay citas\n');
      }

      return _isMonthlyView
          ? _buildMonthlySchedule(filteredAppointments)
          : _buildWeeklySchedule(filteredAppointments);
    });
  }

  // Construir la tabla semanal tipo pizarra (vista mejorada)
  Widget _buildWeeklySchedule(List<Appointment> appointments) {
    // Generar 7 días a partir de _currentDateStart
    final startDate = DateTime(
        _currentDateStart.year, _currentDateStart.month, _currentDateStart.day);
    final weekDays =
        List.generate(7, (index) => startDate.add(Duration(days: index)));

    // Horarios de 9 AM a 4 PM (horas completas)
    final timeSlots =
        List.generate(8, (index) => 9 + index); // 9, 10, 11, 12, 13, 14, 15, 16

    return _buildScheduleView(weekDays, timeSlots, appointments);
  }

  // Construir la tabla mensual tipo pizarra
  Widget _buildMonthlySchedule(List<Appointment> appointments) {
    // Generar todos los días del mes
    final firstDayOfMonth =
        DateTime(_currentMonth.year, _currentMonth.month, 1);
    final lastDayOfMonth =
        DateTime(_currentMonth.year, _currentMonth.month + 1, 0);
    final daysInMonth = lastDayOfMonth.day;

    // Obtener el primer día de la semana del mes (para alinear con el calendario)
    final firstWeekday = firstDayOfMonth.weekday; // 1 = lunes, 7 = domingo
    // Ajustar para que domingo sea 0
    final firstDayOffset = firstWeekday % 7;

    // Generar días del mes (empezando desde el primer día de la semana que contiene el día 1)
    final monthDays = <DateTime>[];
    // Agregar días del mes anterior si es necesario para completar la primera semana
    if (firstDayOffset > 0) {
      final prevMonth =
          DateTime(_currentMonth.year, _currentMonth.month - 1, 0);
      for (int i = prevMonth.day - firstDayOffset + 1;
          i <= prevMonth.day;
          i++) {
        monthDays.add(DateTime(_currentMonth.year, _currentMonth.month - 1, i));
      }
    }
    // Agregar todos los días del mes actual
    for (int i = 1; i <= daysInMonth; i++) {
      monthDays.add(DateTime(_currentMonth.year, _currentMonth.month, i));
    }
    // Agregar días del mes siguiente si es necesario para completar la última semana
    final remainingDays = 7 - (monthDays.length % 7);
    if (remainingDays < 7) {
      for (int i = 1; i <= remainingDays; i++) {
        monthDays.add(DateTime(_currentMonth.year, _currentMonth.month + 1, i));
      }
    }

    // Horarios de 9 AM a 4 PM (horas completas)
    final timeSlots =
        List.generate(8, (index) => 9 + index); // 9, 10, 11, 12, 13, 14, 15, 16

    return _buildScheduleView(monthDays, timeSlots, appointments);
  }

  // Vista compartida para semanal y mensual
  Widget _buildScheduleView(List<DateTime> days, List<int> timeSlots,
      List<Appointment> appointments) {
    return Column(
      children: [
        // Controles de navegación fijos (siempre visibles)
        _buildFixedNavigationHeader(context, days),
        // Tabla de horarios (scrolleable)
        Expanded(
          child: RefreshIndicator(
            onRefresh: () async {
              final controller = Get.find<AppointmentsController>();
              await controller.refreshAppointments();
              await _loadTimeOffs();
            },
            color: Colors.pink.shade600,
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minWidth: constraints.maxWidth > 0
                            ? constraints.maxWidth
                            : MediaQuery.of(context).size.width,
                      ),
                      child: Container(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.shade200,
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Header con días de la semana (sin controles de navegación)
                            _buildWeekHeader(days),
                            // Filas con horarios
                            ...timeSlots.map((hour) => _buildTimeRow(
                                  hour,
                                  days,
                                  appointments,
                                )),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  // Header fijo con controles de navegación (siempre visible)
  Widget _buildFixedNavigationHeader(
      BuildContext context, List<DateTime> weekDays) {
    final firstDay = weekDays.isNotEmpty ? weekDays[0] : DateTime.now();
    final currentMonth = firstDay.month;
    final currentYear = firstDay.year;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade200,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Controles de navegación
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Mes y año (clickeable para seleccionar)
                Row(
                  children: [
                    // Año clickeable
                    GestureDetector(
                      onTap: () => _showYearPicker(context, currentYear),
                      child: Text(
                        currentYear.toString(),
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.pink.shade600,
                          decoration: TextDecoration.underline,
                          decorationColor: Colors.pink.shade600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Mes clickeable
                    GestureDetector(
                      onTap: () => _showMonthPicker(context, currentMonth),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.pink.shade50,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          children: [
                            Text(
                              _getMonthName(currentMonth),
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Colors.pink.shade600,
                                decoration: TextDecoration.underline,
                                decorationColor: Colors.pink.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                // Botones de navegación
                Row(
                  children: [
                    IconButton(
                      icon:
                          Icon(Icons.chevron_left, color: Colors.grey.shade600),
                      onPressed: () {
                        setState(() {
                          if (_isMonthlyView) {
                            // Navegación mensual: ir al mes anterior
                            _currentMonth = DateTime(
                                _currentMonth.year, _currentMonth.month - 1, 1);
                          } else {
                            // Navegación semanal: ir 7 días atrás
                            final now = DateTime.now();
                            final currentStart = DateTime(
                                _currentDateStart.year,
                                _currentDateStart.month,
                                _currentDateStart.day);
                            final newStart =
                                currentStart.subtract(const Duration(days: 7));
                            final today =
                                DateTime(now.year, now.month, now.day);
                            // Solo permitir navegar hacia atrás si no pasamos de hoy
                            if (newStart.isAfter(
                                today.subtract(const Duration(days: 1)))) {
                              _currentDateStart = newStart;
                            } else {
                              // Si intentamos ir antes de hoy, establecer a hoy
                              _currentDateStart = today;
                            }
                          }
                        });
                      },
                      iconSize: 20,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                    TextButton(
                      onPressed: () {
                        setState(() {
                          final now = DateTime.now();
                          if (_isMonthlyView) {
                            _currentMonth = DateTime(now.year, now.month, 1);
                          } else {
                            _currentDateStart =
                                DateTime(now.year, now.month, now.day);
                          }
                        });
                      },
                      child: Text(
                        'Hoy',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.pink.shade600,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.chevron_right,
                          color: Colors.grey.shade600),
                      onPressed: () {
                        setState(() {
                          if (_isMonthlyView) {
                            // Navegación mensual: ir al mes siguiente
                            _currentMonth = DateTime(
                                _currentMonth.year, _currentMonth.month + 1, 1);
                          } else {
                            // Navegación semanal: ir 7 días adelante
                            final currentStart = DateTime(
                                _currentDateStart.year,
                                _currentDateStart.month,
                                _currentDateStart.day);
                            _currentDateStart =
                                currentStart.add(const Duration(days: 7));
                          }
                        });
                      },
                      iconSize: 20,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Header con días de la semana
  Widget _buildWeekHeader(List<DateTime> weekDays) {
    const dayNames = ['DO', 'LU', 'MA', 'MI', 'JU', 'VI', 'SA'];
    const dayColumnWidth = 100.0; // Ancho fijo para cada columna de día

    return Container(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: Colors.grey.shade300,
            width: 1,
          ),
        ),
      ),
      child: IntrinsicHeight(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Celda vacía para el espacio de horarios
            Container(
              width: 70,
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
              child: Center(
                child: Text(
                  'Hora',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade700,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
            // Días de la semana
            ...weekDays.map((day) {
              final isToday = _isToday(day);
              final isCurrentMonth = day.month == _currentMonth.month &&
                  day.year == _currentMonth.year;
              return Container(
                width: dayColumnWidth,
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  border: Border(
                    left: BorderSide(
                      color: Colors.grey.shade300,
                      width: 1,
                    ),
                  ),
                  color: isToday ? Colors.pink.shade50 : Colors.transparent,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      dayNames[day.weekday % 7],
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade600,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color:
                            isToday ? Colors.pink.shade400 : Colors.transparent,
                      ),
                      child: Center(
                        child: Text(
                          day.day.toString(),
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: isToday
                                ? Colors.white
                                : isCurrentMonth
                                    ? Colors.grey.shade800
                                    : Colors.grey.shade400,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  // Fila con horario y citas
  Widget _buildTimeRow(
      int hour, List<DateTime> weekDays, List<Appointment> appointments) {
    const dayColumnWidth = 100.0; // Mismo ancho que el header

    return IntrinsicHeight(
      child: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: Colors.grey.shade200,
              width: 0.5,
            ),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Celda de horario
            Container(
              width: 70,
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
              child: Center(
                child: Text(
                  _formatHour(hour),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey.shade600,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
            // Celdas de citas por día
            ...weekDays.map((day) => Container(
                  width: dayColumnWidth,
                  constraints: const BoxConstraints(minHeight: 70),
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    border: Border(
                      left: BorderSide(
                        color: Colors.grey.shade200,
                        width: 0.5,
                      ),
                    ),
                    color: _isToday(day)
                        ? Colors.pink.shade50.withOpacity(0.3)
                        : Colors.white,
                  ),
                  child: _buildAppointmentsInCell(hour, day, appointments),
                )),
          ],
        ),
      ),
    );
  }

  // Construir las citas que caen en esta celda (hora y día)
  Widget _buildAppointmentsInCell(
      int hour, DateTime day, List<Appointment> appointments) {
    final dayStr = DateFormat('yyyy-MM-dd').format(day);
    final isToday = _isToday(day);

    // Calcular minutos de cita y minutos libres en esta celda
    int appointmentMinutes = 0;
    Appointment? appointmentInCell;

    // Buscar citas que están en esta hora
    for (final apt in appointments) {
      if (apt.date != dayStr) continue;

      try {
        final startParts = apt.startTime.split(':');
        final endParts = apt.endTime.split(':');
        final startHour = int.parse(startParts[0]);
        final startMinute =
            startParts.length > 1 ? int.parse(startParts[1]) : 0;
        final endHour = int.parse(endParts[0]);
        final endMinute = endParts.length > 1 ? int.parse(endParts[1]) : 0;

        final startTotalMinutes = startHour * 60 + startMinute;
        final endTotalMinutes = endHour * 60 + endMinute;
        final hourStartMinutes = hour * 60;
        final hourEndMinutes = (hour + 1) * 60;

        // Verificar si la cita intersecta con esta hora
        if (startTotalMinutes < hourEndMinutes &&
            endTotalMinutes > hourStartMinutes) {
          // Calcular cuántos minutos de la cita están en esta hora
          final overlapStart = startTotalMinutes > hourStartMinutes
              ? startTotalMinutes
              : hourStartMinutes;
          final overlapEnd = endTotalMinutes < hourEndMinutes
              ? endTotalMinutes
              : hourEndMinutes;
          final overlapMinutes = overlapEnd - overlapStart;

          if (overlapMinutes > 0) {
            appointmentMinutes = overlapMinutes;
            appointmentInCell = apt;
            break; // Solo una cita por celda (asumiendo que no hay overlaps)
          }
        }
      } catch (e) {
        continue;
      }
    }

    // Calcular minutos libres en esta hora
    final totalMinutesInHour = 60;
    final freeMinutes = totalMinutesInHour - appointmentMinutes;

    // Determinar si la cita continúa en la siguiente hora o viene de la anterior
    bool continuesToNextHour = false;
    bool continuesFromPreviousHour = false;

    if (appointmentInCell != null) {
      try {
        final startParts = appointmentInCell.startTime.split(':');
        final endParts = appointmentInCell.endTime.split(':');
        final startHour = int.parse(startParts[0]);
        final endHour = int.parse(endParts[0]);
        final endMinute = endParts.length > 1 ? int.parse(endParts[1]) : 0;

        // La cita continúa en la siguiente hora si no termina en esta hora
        continuesToNextHour =
            endHour > hour || (endHour == hour && endMinute > 0);
        // La cita viene de la anterior si no empieza en esta hora
        continuesFromPreviousHour = startHour < hour;
      } catch (e) {
        // Si hay error, asumir que no continúa
      }
    }

    // Si hay cita y espacio libre en la misma hora, mostrar ambos con proporciones
    if (appointmentInCell != null &&
        freeMinutes > 0 &&
        isToday &&
        _userRole == 'employee') {
      // Verificar si el espacio libre está en esta misma hora
      try {
        final endParts = appointmentInCell.endTime.split(':');
        final endHour = int.parse(endParts[0]);
        final endMinute = endParts.length > 1 ? int.parse(endParts[1]) : 0;

        // Si la cita termina en esta hora (no cruza a la siguiente), hay espacio libre
        if (endHour == hour && endMinute < 60) {
          // Calcular el tiempo disponible (siguiente bloque de hora completa)
          final availableTime = _calculateAvailableTimeAfter(appointmentInCell);

          if (availableTime != null) {
            // Calcular alturas proporcionales usando altura fija de 70 (minHeight de la celda)
            const totalHeight = 70.0;
            final appointmentHeight =
                (totalHeight * appointmentMinutes) / totalMinutesInHour;
            final freeHeight = (totalHeight * freeMinutes) / totalMinutesInHour;

            // Altura mínima para que el contenido sea visible
            const minChipHeight = 20.0;
            final finalAppointmentHeight = appointmentHeight > minChipHeight
                ? appointmentHeight
                : minChipHeight;
            final finalFreeHeight =
                freeHeight > minChipHeight ? freeHeight : minChipHeight;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                ClipRect(
                  child: SizedBox(
                    height: finalAppointmentHeight,
                    child: _buildAppointmentChip(
                      appointmentInCell,
                      continuesFromPreviousHour: continuesFromPreviousHour,
                      continuesToNextHour: continuesToNextHour,
                    ),
                  ),
                ),
                ClipRect(
                  child: SizedBox(
                    height: finalFreeHeight,
                    child:
                        _buildFreeSpaceChip(appointmentInCell, availableTime),
                  ),
                ),
              ],
            );
          }
        }
      } catch (e) {
        // Si hay error, continuar con mostrar solo la cita
      }

      // Verificar si el espacio libre después de la cita está bloqueado por time-off
      final isBlockedAfterAppointment = _isHourBlockedByTimeOff(hour, day);
      if (isBlockedAfterAppointment) {
        // Si está bloqueado, mostrar solo la cita sin espacio libre
        return _buildAppointmentChip(
          appointmentInCell,
          continuesFromPreviousHour: continuesFromPreviousHour,
          continuesToNextHour: continuesToNextHour,
        );
      }

      // Si no hay espacio libre en esta hora, mostrar solo la cita
      return _buildAppointmentChip(
        appointmentInCell,
        continuesFromPreviousHour: continuesFromPreviousHour,
        continuesToNextHour: continuesToNextHour,
      );
    } else if (appointmentInCell != null) {
      // Solo hay cita, mostrar solo la cita
      return _buildAppointmentChip(
        appointmentInCell,
        continuesFromPreviousHour: continuesFromPreviousHour,
        continuesToNextHour: continuesToNextHour,
      );
    } else {
      // No hay cita, verificar si está bloqueado por time-off
      final isBlocked = _isHourBlockedByTimeOff(hour, day);
      if (isBlocked) {
        print(
            '🚫 Hora bloqueada por time-off: $hour:00 el ${DateFormat('yyyy-MM-dd').format(day)}');
        return _buildTimeOffBlock(hour, day, null);
      }

      // Solo hay espacio libre, mostrar componente de espacio disponible (solo si es hoy y es empleado)
      if (freeMinutes > 0 && isToday && _userRole == 'employee') {
        final availableTime = TimeOfDay(hour: hour, minute: 0);
        return _buildFreeSpaceChipForEmptyHour(hour, day, availableTime);
      }
    }

    return const SizedBox.shrink();
  }

  // Chip pequeño para mostrar cita en la celda (estilo similar a la imagen)
  Widget _buildAppointmentChip(
    Appointment appointment, {
    bool continuesFromPreviousHour = false,
    bool continuesToNextHour = false,
  }) {
    final statusColor = _getStatusColor(appointment.status);

    // Si es un time-off, mostrar el tipo en lugar de cliente/servicio
    String? clientName;
    String? serviceName;
    if (_isTimeOff(appointment)) {
      final timeOffType = appointment.status.toLowerCase();
      clientName = _getTimeOffLabel(timeOffType); // "Vacaciones" o "Descanso"
      serviceName = null; // No mostrar servicio para time-offs
    } else {
      clientName = appointment.user?['name'] ?? 'Cliente';
      if (appointment.appointmentServices != null &&
          appointment.appointmentServices!.isNotEmpty) {
        serviceName = appointment.appointmentServices!.first['service']
                ?['name'] ??
            'Servicio';
      } else {
        serviceName = 'Servicio';
      }
    }

    // Si la cita continúa en la siguiente hora, no poner margen inferior
    // Si viene de la anterior, no poner margen superior
    final margin = EdgeInsets.only(
      bottom: continuesToNextHour ? 0 : 3,
      top: continuesFromPreviousHour ? 0 : 0,
    );

    // Si la cita cruza horas, usar bordes redondeados solo en los extremos
    BorderRadius borderRadius;
    if (continuesFromPreviousHour && continuesToNextHour) {
      // En el medio: sin bordes redondeados
      borderRadius = BorderRadius.zero;
    } else if (continuesFromPreviousHour) {
      // Al final: redondeado abajo
      borderRadius = const BorderRadius.only(
        bottomLeft: Radius.circular(4),
        bottomRight: Radius.circular(4),
      );
    } else if (continuesToNextHour) {
      // Al inicio: redondeado arriba
      borderRadius = const BorderRadius.only(
        topLeft: Radius.circular(4),
        topRight: Radius.circular(4),
      );
    } else {
      // Cita completa en una hora: todos los bordes redondeados
      borderRadius = BorderRadius.circular(4);
    }

    final container = Container(
      margin: margin,
      padding: continuesFromPreviousHour
          ? EdgeInsets.zero
          : const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: BoxDecoration(
        color: statusColor,
        borderRadius: borderRadius,
      ),
      child: continuesFromPreviousHour
          ? const SizedBox.shrink()
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  clientName ?? 'Cliente',
                  style: const TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    height: 1.2,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (serviceName != null && serviceName.isNotEmpty) ...[
                  const SizedBox(height: 1),
                  Text(
                    serviceName,
                    style: TextStyle(
                      fontSize: 8,
                      color: Colors.white.withOpacity(0.9),
                      height: 1.1,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
    );

    // Si viene de la hora anterior, no hacer clickeable
    if (continuesFromPreviousHour) {
      return container;
    }

    return GestureDetector(
      onTap: () => _showAppointmentDetails(appointment),
      child: container,
    );
  }

  // Obtener color según el tipo de time-off
  // Colores de time-offs (tiempo fuera):
  // - vacation (vacaciones): Azul
  // - break (descanso): Naranja
  // - unavailable (no disponible): Gris
  Color _getTimeOffColor(String? type) {
    switch (type?.toLowerCase()) {
      case 'vacation':
        return Colors.blue.shade300; // Azul para vacaciones
      case 'break':
        return Colors.orange.shade300; // Naranja para descanso
      case 'unavailable':
        return Colors.grey.shade300; // Gris para no disponible
      default:
        return Colors.grey.shade300;
    }
  }

  // Obtener color de borde según el tipo de time-off
  Color _getTimeOffBorderColor(String? type) {
    switch (type?.toLowerCase()) {
      case 'vacation':
        return Colors.blue.shade700;
      case 'break':
        return Colors.orange.shade700;
      case 'unavailable':
        return Colors.grey.shade700;
      default:
        return Colors.grey.shade700;
    }
  }

  // Obtener color de texto según el tipo de time-off
  Color _getTimeOffTextColor(String? type) {
    switch (type?.toLowerCase()) {
      case 'vacation':
        return Colors.blue.shade900;
      case 'break':
        return Colors.orange.shade900;
      case 'unavailable':
        return Colors.grey.shade900;
      default:
        return Colors.grey.shade900;
    }
  }

  // Obtener texto según el tipo de time-off
  String _getTimeOffLabel(String? type) {
    switch (type?.toLowerCase()) {
      case 'vacation':
        return 'Vacaciones';
      case 'break':
        return 'Descanso';
      case 'unavailable':
        return 'Descanso'; // unavailable se mapea a Descanso
      default:
        return 'Descanso';
    }
  }

  // Widget para mostrar bloqueo de time-off
  Widget _buildTimeOffBlock(
      int hour, DateTime day, Map<String, dynamic>? timeOff) {
    final dayStr = DateFormat('yyyy-MM-dd').format(day);
    String? timeOffType;

    // Buscar el time-off que corresponde a esta hora
    if (timeOff == null) {
      for (final to in _timeOffs) {
        final startDate = to['start_date'] as String?;
        final endDate = to['end_date'] as String?;
        final startTime = to['start_time'] as String?;
        final endTime = to['end_time'] as String?;

        if (startDate != null && endDate != null) {
          if (dayStr.compareTo(startDate) >= 0 &&
              dayStr.compareTo(endDate) <= 0) {
            if (startTime != null && endTime != null) {
              try {
                final startParts = startTime.split(':');
                final endParts = endTime.split(':');
                final startHour = int.parse(startParts[0]);
                final startMinute =
                    startParts.length > 1 ? int.parse(startParts[1]) : 0;
                final endHour = int.parse(endParts[0]);
                final endMinute =
                    endParts.length > 1 ? int.parse(endParts[1]) : 0;

                final timeOffStartMinutes = startHour * 60 + startMinute;
                final timeOffEndMinutes = endHour * 60 + endMinute;
                final hourStartMinutes = hour * 60;
                final hourEndMinutes = (hour + 1) * 60;

                if (timeOffStartMinutes < hourEndMinutes &&
                    timeOffEndMinutes > hourStartMinutes) {
                  timeOffType = to['type'] as String?;
                  break;
                }
              } catch (e) {
                continue;
              }
            } else {
              // Día completo
              timeOffType = to['type'] as String?;
              break;
            }
          }
        }
      }
    } else {
      timeOffType = timeOff['type'] as String?;
    }

    final color = _getTimeOffColor(timeOffType);
    final borderColor = _getTimeOffBorderColor(timeOffType);
    final textColor = _getTimeOffTextColor(timeOffType);
    final label = _getTimeOffLabel(timeOffType);

    return Container(
      margin: const EdgeInsets.only(bottom: 3, top: 2),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        border: Border.all(
          color: borderColor,
          width: 1.5,
          style: BorderStyle.solid,
        ),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.block,
            size: 12,
            color: textColor,
          ),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 8,
                color: textColor,
                fontWeight: FontWeight.w600,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  // Chip para mostrar espacio libre (blanco/gris claro, clickeable)
  Widget _buildFreeSpaceChip(Appointment appointment, TimeOfDay availableTime) {
    return GestureDetector(
      onTap: () {
        final context = Get.context;
        if (context != null) {
          _showOptionDialog(context, appointment, null);
        }
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 3, top: 2),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(
            color: Colors.grey.shade400,
            width: 1.5,
            style: BorderStyle.solid,
          ),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.add_circle_outline,
              size: 12,
              color: Colors.pink.shade600,
            ),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                'Disponible ${_formatTimeOfDay(availableTime)}',
                style: TextStyle(
                  fontSize: 8,
                  color: Colors.blue.shade700,
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Chip para mostrar espacio libre en hora completamente vacía
  Widget _buildFreeSpaceChipForEmptyHour(
      int hour, DateTime day, TimeOfDay availableTime) {
    return GestureDetector(
      onTap: () {
        final context = Get.context;
        if (context != null) {
          _showOptionDialog(
              context, null, {'day': day, 'hour': hour, 'time': availableTime});
        }
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 3, top: 2),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(
            color: Colors.grey.shade400,
            width: 1.5,
            style: BorderStyle.solid,
          ),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.add_circle_outline,
              size: 12,
              color: Colors.pink.shade600,
            ),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                'Disponible ${_formatTimeOfDay(availableTime)}',
                style: TextStyle(
                  fontSize: 8,
                  color: Colors.blue.shade700,
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Cargar time-offs del empleado (ahora desde appointments con estados especiales)
  Future<void> _loadTimeOffs() async {
    try {
      final storageService = Get.find<StorageService>();
      final userId = await storageService.getUserId();
      if (userId != null) {
        // Los time-offs ahora son appointments con estados: vacation, break, unavailable
        final appointmentsController = Get.find<AppointmentsController>();
        final allAppointments = appointmentsController.appointments;

        // Filtrar appointments que son time-offs (estados: vacation, break, unavailable)
        final timeOffAppointments = allAppointments.where((apt) {
          final status = apt.status.toLowerCase();
          return status == 'vacation' ||
              status == 'break' ||
              status == 'unavailable';
        }).toList();

        // Convertir appointments a formato de time-off para compatibilidad
        final timeOffs = timeOffAppointments.map((apt) {
          return {
            'id': apt.id,
            'start_date': apt.date,
            'end_date':
                apt.date, // Por ahora, mismo día (se puede extender después)
            'start_time': apt.startTime,
            'end_time': apt.endTime,
            'type': apt.status.toLowerCase(), // vacation, break, unavailable
            'reason': apt.notes,
          };
        }).toList();

        print('📅 Time-offs cargados (desde appointments): ${timeOffs.length}');

        // Mostrar qué hay para HOY
        final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
        print('\n📆 CALENDARIO DE HOY ($today):');
        print('═══════════════════════════════════════════');

        for (var timeOff in timeOffs) {
          final startDate = _normalizeDate(timeOff['start_date']?.toString());
          final endDate = _normalizeDate(timeOff['end_date']?.toString());

          print('  - Time-off: ${timeOff['type']}');
          print(
              '    start_date: ${timeOff['start_date']} (normalizado: $startDate)');
          print('    end_date: ${timeOff['end_date']} (normalizado: $endDate)');
          print('    start_time: ${timeOff['start_time']}');
          print('    end_time: ${timeOff['end_time']}');

          // Verificar si aplica para hoy
          if (startDate.isNotEmpty && endDate.isNotEmpty) {
            if (today.compareTo(startDate) >= 0 &&
                today.compareTo(endDate) <= 0) {
              print('    ✅ APLICA PARA HOY');
            } else {
              print('    ❌ NO aplica para hoy');
            }
          }
          print('');
        }
        if (mounted) {
          setState(() {
            _timeOffs = timeOffs;
          });
        }
      }
    } catch (e) {
      print('❌ Error cargando time-offs: $e');
    }
  }

  // Normalizar fecha de cualquier formato a yyyy-MM-dd
  String _normalizeDate(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return '';
    // Si viene como ISO 8601 (2026-01-12T00:00:00.000Z), extraer solo la fecha
    if (dateStr.contains('T')) {
      return dateStr.split('T')[0];
    }
    // Si viene como "yyyy-MM-dd", devolverlo tal cual
    if (dateStr.length >= 10) {
      return dateStr.substring(0, 10);
    }
    return dateStr;
  }

  // Verificar si una hora está bloqueada por un time-off
  bool _isHourBlockedByTimeOff(int hour, DateTime day) {
    final dayStr = DateFormat('yyyy-MM-dd').format(day);

    for (final timeOff in _timeOffs) {
      final startDateRaw = timeOff['start_date'];
      final endDateRaw = timeOff['end_date'];
      final startTime = timeOff['start_time'] as String?;
      final endTime = timeOff['end_time'] as String?;

      // Normalizar fechas
      final startDate = _normalizeDate(startDateRaw?.toString());
      final endDate = _normalizeDate(endDateRaw?.toString());

      // Si no hay tiempo específico, es un bloqueo de día completo
      if (startTime == null ||
          endTime == null ||
          startTime.isEmpty ||
          endTime.isEmpty) {
        // Verificar si el día está en el rango
        if (startDate.isNotEmpty && endDate.isNotEmpty) {
          if (dayStr.compareTo(startDate) >= 0 &&
              dayStr.compareTo(endDate) <= 0) {
            print(
                '✅ Time-off de día completo encontrado: ${timeOff['type']} para día $dayStr bloquea toda la hora $hour');
            return true;
          }
        }
        continue;
      }

      // Verificar si el día está en el rango
      if (startDate.isNotEmpty && endDate.isNotEmpty) {
        if (dayStr.compareTo(startDate) >= 0 &&
            dayStr.compareTo(endDate) <= 0) {
          // Verificar si la hora está en el rango de tiempo bloqueado
          try {
            // Normalizar tiempos (remover segundos si existen)
            final startTimeParts = startTime.split(':');
            final endTimeParts = endTime.split(':');
            final normalizedStartTime = startTimeParts.length >= 2
                ? '${startTimeParts[0]}:${startTimeParts[1]}'
                : startTime;
            final normalizedEndTime = endTimeParts.length >= 2
                ? '${endTimeParts[0]}:${endTimeParts[1]}'
                : endTime;

            final startParts = normalizedStartTime.split(':');
            final endParts = normalizedEndTime.split(':');
            final startHour = int.parse(startParts[0]);
            final startMinute =
                startParts.length > 1 ? int.parse(startParts[1]) : 0;
            final endHour = int.parse(endParts[0]);
            final endMinute = endParts.length > 1 ? int.parse(endParts[1]) : 0;

            // Convertir a minutos totales para comparación
            final timeOffStartMinutes = startHour * 60 + startMinute;
            final timeOffEndMinutes = endHour * 60 + endMinute;
            final hourStartMinutes = hour * 60;
            final hourEndMinutes = (hour + 1) * 60;

            // Verificar si el time-off se superpone con esta hora
            // Dos intervalos se superponen si:
            // - El inicio del time-off está dentro de la hora, O
            // - El fin del time-off está dentro de la hora, O
            // - El time-off contiene completamente la hora
            if (timeOffStartMinutes < hourEndMinutes &&
                timeOffEndMinutes > hourStartMinutes) {
              print(
                  '✅ Time-off encontrado: ${timeOff['type']} de $normalizedStartTime a $normalizedEndTime bloquea hora $hour del día $dayStr');
              return true;
            }
          } catch (e) {
            print('❌ Error parseando tiempo de time-off: $e');
            continue;
          }
        }
      }
    }
    return false;
  }

  // Utilidades
  String _formatHour(int hour) {
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
    return '$displayHour:00 $period';
  }

  // Formatear TimeOfDay a formato de 12 horas (AM/PM)
  String _formatTimeOfDay(TimeOfDay time) {
    final period = time.hour >= 12 ? 'PM' : 'AM';
    final displayHour =
        time.hour > 12 ? time.hour - 12 : (time.hour == 0 ? 12 : time.hour);
    final minutes = time.minute.toString().padLeft(2, '0');
    return '$displayHour:$minutes $period';
  }

  bool _isToday(DateTime day) {
    final now = DateTime.now();
    return day.year == now.year && day.month == now.month && day.day == now.day;
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Colors.orange.shade600;
      case 'confirmed':
        return Colors.green.shade600;
      case 'completed':
        return Colors.blue.shade600;
      case 'cancelled':
        return Colors.red.shade600;
      default:
        return Colors.grey.shade600;
    }
  }

  String _getMonthName(int month) {
    const months = [
      'Enero',
      'Febrero',
      'Marzo',
      'Abril',
      'Mayo',
      'Junio',
      'Julio',
      'Agosto',
      'Septiembre',
      'Octubre',
      'Noviembre',
      'Diciembre'
    ];
    return months[month - 1];
  }

  // Mostrar selector de año
  Future<void> _showYearPicker(BuildContext context, int currentYear) async {
    final now = DateTime.now();
    final currentYearNum = now.year;
    // Solo años desde el año actual en adelante (hasta 5 años adelante)
    final years = List.generate(6, (index) => currentYearNum + index);

    final selectedYear = await showDialog<int>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Seleccionar Año'),
          content: SizedBox(
            width: double.maxFinite,
            height: 300,
            child: ListView.builder(
              itemCount: years.length,
              itemBuilder: (BuildContext context, int index) {
                final year = years[index];
                final isSelected = year == currentYear;
                return ListTile(
                  title: Text(
                    year.toString(),
                    style: TextStyle(
                      fontWeight:
                          isSelected ? FontWeight.bold : FontWeight.normal,
                      color: isSelected ? Colors.blue.shade600 : Colors.black,
                    ),
                  ),
                  trailing: isSelected
                      ? Icon(Icons.check, color: Colors.pink.shade600)
                      : null,
                  onTap: () {
                    Navigator.of(dialogContext).pop(year);
                  },
                );
              },
            ),
          ),
        );
      },
    );

    if (selectedYear != null) {
      setState(() {
        if (_isMonthlyView) {
          _currentMonth = DateTime(selectedYear, _currentMonth.month, 1);
        } else {
          _currentDateStart = DateTime(
              selectedYear, _currentDateStart.month, _currentDateStart.day);
        }
      });
    }
  }

  // Mostrar selector de mes
  Future<void> _showMonthPicker(BuildContext context, int currentMonth) async {
    final now = DateTime.now();
    final currentYearNum = now.year;
    final currentMonthNum = now.month;

    // Obtener el año del calendario actual
    final calendarYear =
        _isMonthlyView ? _currentMonth.year : _currentDateStart.year;

    // Si el año es el actual, solo mostrar meses desde el mes actual en adelante
    final allMonths = [
      {'name': 'Enero', 'number': 1},
      {'name': 'Febrero', 'number': 2},
      {'name': 'Marzo', 'number': 3},
      {'name': 'Abril', 'number': 4},
      {'name': 'Mayo', 'number': 5},
      {'name': 'Junio', 'number': 6},
      {'name': 'Julio', 'number': 7},
      {'name': 'Agosto', 'number': 8},
      {'name': 'Septiembre', 'number': 9},
      {'name': 'Octubre', 'number': 10},
      {'name': 'Noviembre', 'number': 11},
      {'name': 'Diciembre', 'number': 12},
    ];

    final availableMonths = calendarYear == currentYearNum
        ? allMonths
            .where((m) => (m['number'] as int) >= currentMonthNum)
            .toList()
        : allMonths;

    final selectedMonth = await showDialog<int>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Seleccionar Mes'),
          content: SizedBox(
            width: double.maxFinite,
            height: 300,
            child: ListView.builder(
              itemCount: availableMonths.length,
              itemBuilder: (BuildContext context, int index) {
                final month = availableMonths[index];
                final monthNumber = month['number'] as int;
                final isSelected = monthNumber == currentMonth;
                return ListTile(
                  title: Text(
                    month['name'] as String,
                    style: TextStyle(
                      fontWeight:
                          isSelected ? FontWeight.bold : FontWeight.normal,
                      color: isSelected ? Colors.blue.shade600 : Colors.black,
                    ),
                  ),
                  trailing: isSelected
                      ? Icon(Icons.check, color: Colors.pink.shade600)
                      : null,
                  onTap: () {
                    Navigator.of(dialogContext).pop(monthNumber);
                  },
                );
              },
            ),
          ),
        );
      },
    );

    if (selectedMonth != null) {
      setState(() {
        final now = DateTime.now();
        if (_isMonthlyView) {
          // Asegurar que no sea una fecha en el pasado
          final newDate = DateTime(calendarYear, selectedMonth, 1);
          final todayStart = DateTime(now.year, now.month, 1);
          _currentMonth = newDate.isBefore(todayStart) ? todayStart : newDate;
        } else {
          // Asegurar que la fecha no sea en el pasado
          int day = _currentDateStart.day;
          if (calendarYear == now.year && selectedMonth == now.month) {
            day = now.day; // Si es el mes actual, usar el día actual
          } else if (calendarYear == now.year && selectedMonth < now.month) {
            // No debería pasar porque el selector solo muestra meses válidos
            day = 1;
          }
          final newDate = DateTime(calendarYear, selectedMonth, day);
          final today = DateTime(now.year, now.month, now.day);
          _currentDateStart = newDate.isBefore(today) ? today : newDate;
        }
      });
    }
  }

  String _getStatusText(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return 'Pendiente';
      case 'confirmed':
        return 'Confirmada';
      case 'completed':
        return 'Completada';
      case 'cancelled':
        return 'Cancelada';
      default:
        return status;
    }
  }

  String _formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      return '${date.day} de ${_getMonthName(date.month)}, ${date.year}';
    } catch (e) {
      return dateStr;
    }
  }

  String _formatTime(String timeStr) {
    try {
      final parts = timeStr.split(':');
      final hour = int.parse(parts[0]);
      final minute = parts.length > 1 ? int.parse(parts[1]) : 0;
      final period = hour >= 12 ? 'PM' : 'AM';
      final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
      return '${displayHour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')} $period';
    } catch (e) {
      return timeStr;
    }
  }

  // Verificar si la cita es dentro de las próximas 48 horas
  bool _canCancelAppointment(Appointment appointment) {
    try {
      // Parsear fecha y hora de la cita
      final dateParts = appointment.date.split('-');
      final timeParts = appointment.startTime.split(':');

      final appointmentDateTime = DateTime(
        int.parse(dateParts[0]), // año
        int.parse(dateParts[1]), // mes
        int.parse(dateParts[2]), // día
        int.parse(timeParts[0]), // hora
        timeParts.length > 1 ? int.parse(timeParts[1]) : 0, // minuto
      );

      // Obtener fecha y hora actual
      final now = DateTime.now();

      // Calcular la diferencia
      final difference = appointmentDateTime.difference(now);

      // Solo se puede cancelar si:
      // 1. La cita es en el futuro (difference > 0)
      // 2. La diferencia es menor a 48 horas (antes de las 48 horas)
      // 3. La cita no está ya cancelada
      return difference > Duration.zero &&
          difference.inHours < 48 &&
          appointment.status.toLowerCase() != 'cancelled';
    } catch (e) {
      // Si hay error al parsear, permitir cancelar (fallback)
      return appointment.status.toLowerCase() != 'cancelled';
    }
  }

  // Verificar si un appointment es un time-off
  bool _isTimeOff(Appointment appointment) {
    final status = appointment.status.toLowerCase();
    return status == 'vacation' || status == 'break' || status == 'unavailable';
  }

  // Mostrar diálogo simplificado para time-offs
  void _showTimeOffDetails(BuildContext context, Appointment appointment) {
    final timeOffType = appointment.status.toLowerCase();
    final timeOffLabel = _getTimeOffLabel(timeOffType);
    final timeOffColor = _getTimeOffColor(timeOffType);

    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: timeOffColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  timeOffLabel,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey.shade800,
                  ),
                ),
              ),
            ],
          ),
          content: const SizedBox.shrink(),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(
                'Cerrar',
                style: TextStyle(color: Colors.grey.shade600),
              ),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(dialogContext).pop();
                try {
                  final controller = Get.find<AppointmentsController>();
                  await controller.cancelAppointment(appointment.id);
                  await _loadTimeOffs(); // Refrescar time-offs después de cancelar
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('$timeOffLabel cancelado exitosamente'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                            'Error al cancelar: ${ErrorHandler.getErrorMessage(e)}'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                }
              },
              child: Text(
                'Cancelar Estado',
                style: TextStyle(
                  color: Colors.red.shade600,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // Mostrar diálogo con detalles de la cita
  void _showAppointmentDetails(Appointment appointment) {
    final context = Get.context;
    if (context == null) return;

    // Si es un time-off, mostrar diálogo simplificado
    if (_isTimeOff(appointment)) {
      _showTimeOffDetails(context, appointment);
      return;
    }

    final clientName = appointment.user?['name'] ?? 'Cliente';
    final clientPhone = appointment.user?['phone'] ?? 'No disponible';
    final clientEmail = appointment.user?['email'] ?? 'No disponible';

    String serviceName = 'No especificado';
    String serviceDuration = '';
    if (appointment.appointmentServices != null &&
        appointment.appointmentServices!.isNotEmpty) {
      final firstService = appointment.appointmentServices!.first;
      serviceName = firstService['service']?['name'] ?? 'No especificado';
      serviceDuration = firstService['service']?['duration']?.toString() ?? '';
    }

    final statusText = _getStatusText(appointment.status);
    final statusColor = _getStatusColor(appointment.status);

    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: statusColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Detalles de la Cita',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey.shade800,
                  ),
                ),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Estado
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: statusColor, width: 1),
                  ),
                  child: Text(
                    statusText,
                    style: TextStyle(
                      color: statusColor,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Cliente
                _buildDetailRow(Icons.person, 'Cliente', clientName),
                const SizedBox(height: 12),
                _buildDetailRow(Icons.phone, 'Teléfono', clientPhone),
                const SizedBox(height: 12),
                _buildDetailRow(Icons.email, 'Email', clientEmail),
                const SizedBox(height: 16),

                // Servicio
                Divider(color: Colors.grey.shade300),
                const SizedBox(height: 16),
                _buildDetailRow(Icons.build, 'Servicio', serviceName),
                if (serviceDuration.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  _buildDetailRow(Icons.access_time, 'Duración',
                      '$serviceDuration minutos'),
                ],
                const SizedBox(height: 16),

                // Fecha y hora
                Divider(color: Colors.grey.shade300),
                const SizedBox(height: 16),
                _buildDetailRow(Icons.calendar_today, 'Fecha',
                    _formatDate(appointment.date)),
                const SizedBox(height: 12),
                _buildDetailRow(Icons.schedule, 'Hora',
                    '${_formatTime(appointment.startTime)} - ${_formatTime(appointment.endTime)}'),
                const SizedBox(height: 16),

                // Precio
                Divider(color: Colors.grey.shade300),
                const SizedBox(height: 16),
                _buildDetailRow(Icons.attach_money, 'Precio Total',
                    '\$${appointment.totalPrice.toStringAsFixed(2)}'),

                // Notas
                if (appointment.notes != null &&
                    appointment.notes!.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Divider(color: Colors.grey.shade300),
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.note, size: 20, color: Colors.grey.shade600),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Notas',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Colors.grey.shade600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              appointment.notes!,
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey.shade800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          actions: [
            // Botón Cancelar Cita (solo si es antes de 48 horas)
            if (_canCancelAppointment(appointment))
              TextButton(
                onPressed: () async {
                  Navigator.of(dialogContext).pop();
                  final shouldCancel =
                      await _confirmCancelAppointment(context, appointment);
                  if (shouldCancel) {
                    try {
                      final controller = Get.find<AppointmentsController>();
                      await controller.cancelAppointment(appointment.id);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Cita cancelada exitosamente'),
                            backgroundColor: Colors.green,
                          ),
                        );
                      }
                    } catch (e) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                                'Error al cancelar la cita: ${e.toString()}'),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    }
                  }
                },
                child: Text(
                  'Cancelar Cita',
                  style: TextStyle(
                    color: Colors.red.shade600,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              )
            else
              // Mostrar mensaje si no se puede cancelar
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Text(
                  appointment.status.toLowerCase() == 'cancelled'
                      ? 'Esta cita ya está cancelada'
                      : 'No se puede cancelar. La cita debe ser dentro de las próximas 48 horas',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                    fontStyle: FontStyle.italic,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            // Botón Cambiar Fecha/Hora
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                _showChangeDateDialog(context, appointment);
              },
              child: Text(
                'Cambiar Fecha',
                style: TextStyle(
                  color: Colors.pink.shade600,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            // Botón Crear Cita Después (solo para empleados y solo si no está confirmada)
            if (_userRole == 'employee' &&
                appointment.status.toLowerCase() != 'confirmed')
              TextButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop();
                  _showCreateQuickAppointmentDialog(context, appointment);
                },
                child: Text(
                  'Crear Cita Después',
                  style: TextStyle(
                    color: Colors.green.shade600,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            // Botón Cerrar
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(
                'Cerrar',
                style: TextStyle(
                  color: Colors.grey.shade600,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: Colors.grey.shade600),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade800,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<bool> _confirmCancelAppointment(
      BuildContext context, Appointment appointment) async {
    // Validar que el empleado pueda cancelar esta cita (después de las 4 PM, solo día siguiente)
    final appointmentDate = DateTime.parse(appointment.date);
    if (!_isDateValidForEmployeeModification(appointmentDate)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Después de las 4 PM, solo puedes cancelar citas del día siguiente en adelante.',
          ),
          backgroundColor: Colors.orange,
        ),
      );
      return false;
    }

    return await showDialog<bool>(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: const Text('¿Cancelar cita?'),
              content: Text(
                  '¿Estás seguro de que deseas cancelar la cita del ${_formatDate(appointment.date)}?'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: Text(
                    'No',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  child: Text(
                    'Sí, cancelar',
                    style: TextStyle(color: Colors.red.shade600),
                  ),
                ),
              ],
            );
          },
        ) ??
        false;
  }

  // Diálogo para cambiar fecha/hora según el estado de la cita
  void _showChangeDateDialog(BuildContext context, Appointment appointment) {
    // Validar que el empleado pueda modificar esta cita (después de las 4 PM, solo día siguiente)
    final appointmentDate = DateTime.parse(appointment.date);
    if (!_isDateValidForEmployeeModification(appointmentDate)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Después de las 4 PM, solo puedes modificar citas del día siguiente en adelante.',
          ),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final status = appointment.status.toLowerCase();
    final isConfirmed = status == 'confirmed';
    final isPending = status == 'pending';

    // Parsear fecha y hora actuales
    final dateParts = appointment.date.split('-');
    final timeParts = appointment.startTime.split(':');

    DateTime currentDate = DateTime.now();
    TimeOfDay currentTime = TimeOfDay.now();

    try {
      currentDate = DateTime(
        int.parse(dateParts[0]),
        int.parse(dateParts[1]),
        int.parse(dateParts[2]),
      );
      currentTime = TimeOfDay(
        hour: int.parse(timeParts[0]),
        minute: timeParts.length > 1 ? int.parse(timeParts[1]) : 0,
      );
    } catch (e) {
      // Si hay error, usar valores por defecto
    }

    DateTime? selectedDate = isConfirmed ? currentDate : null;
    TimeOfDay? selectedTime = isConfirmed ? currentTime : null;

    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: Text(
                isConfirmed ? 'Cambiar Horario' : 'Cambiar Fecha',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade800,
                ),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (isConfirmed) ...[
                      Text(
                        'Solo puedes cambiar el horario de la cita.',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Selector de hora
                      ListTile(
                        leading: Icon(Icons.access_time,
                            color: Colors.blue.shade600),
                        title: Text('Hora'),
                        subtitle: Text(
                          selectedTime != null
                              ? _formatTimeOfDay(selectedTime!)
                              : _formatTimeOfDay(currentTime),
                        ),
                        onTap: () async {
                          final picked = await showTimePicker(
                            context: context,
                            initialTime: selectedTime ?? currentTime,
                            builder: (context, child) {
                              return Theme(
                                data: Theme.of(context).copyWith(
                                  colorScheme: ColorScheme.light(
                                    primary: Colors.blue.shade600,
                                  ),
                                ),
                                child: child!,
                              );
                            },
                          );
                          if (picked != null) {
                            setState(() {
                              selectedTime = picked;
                            });
                          }
                        },
                      ),
                    ] else if (isPending) ...[
                      Text(
                        'Puedes cambiar la fecha, pero debe ser al menos 48 horas después de hoy.',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Selector de fecha
                      ListTile(
                        leading: Icon(Icons.calendar_today,
                            color: Colors.blue.shade600),
                        title: Text('Fecha'),
                        subtitle: Text(
                          selectedDate != null
                              ? _formatDate(
                                  '${selectedDate!.year}-${selectedDate!.month.toString().padLeft(2, '0')}-${selectedDate!.day.toString().padLeft(2, '0')}')
                              : _formatDate(appointment.date),
                        ),
                        onTap: () async {
                          // Para empleados, usar la validación de 4 PM
                          final minDate = _getMinDateForEmployeeModification();
                          // Para citas pending, debe ser al menos 48 horas después de hoy
                          final now = DateTime.now();
                          final minDateWith48Hours =
                              now.add(const Duration(hours: 48));
                          // Usar la fecha más restrictiva (la más tardía)
                          final finalMinDate =
                              minDate.isAfter(minDateWith48Hours)
                                  ? minDate
                                  : minDateWith48Hours;

                          final picked = await showDatePicker(
                            context: context,
                            initialDate: selectedDate ?? currentDate,
                            firstDate: finalMinDate,
                            lastDate:
                                DateTime.now().add(const Duration(days: 365)),
                            builder: (context, child) {
                              return Theme(
                                data: Theme.of(context).copyWith(
                                  colorScheme: ColorScheme.light(
                                    primary: Colors.blue.shade600,
                                  ),
                                ),
                                child: child!,
                              );
                            },
                          );
                          if (picked != null) {
                            setState(() {
                              selectedDate = picked;
                              // Si se cambia la fecha, también permitir cambiar la hora
                              selectedTime ??= currentTime;
                            });
                          }
                        },
                      ),
                      const SizedBox(height: 8),
                      // Selector de hora (solo si se seleccionó fecha)
                      if (selectedDate != null) ...[
                        ListTile(
                          leading: Icon(Icons.access_time,
                              color: Colors.blue.shade600),
                          title: Text('Hora'),
                          subtitle: Text(
                            selectedTime != null
                                ? _formatTimeOfDay(selectedTime!)
                                : _formatTimeOfDay(currentTime),
                          ),
                          onTap: () async {
                            final picked = await showTimePicker(
                              context: context,
                              initialTime: selectedTime ?? currentTime,
                              builder: (context, child) {
                                return Theme(
                                  data: Theme.of(context).copyWith(
                                    colorScheme: ColorScheme.light(
                                      primary: Colors.blue.shade600,
                                    ),
                                  ),
                                  child: child!,
                                );
                              },
                            );
                            if (picked != null) {
                              setState(() {
                                selectedTime = picked;
                              });
                            }
                          },
                        ),
                      ],
                    ] else ...[
                      Text(
                        'No se puede cambiar la fecha de esta cita.',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.red.shade600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: Text(
                    'Cancelar',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                ),
                if (isConfirmed || isPending)
                  TextButton(
                    onPressed: () async {
                      if (isConfirmed) {
                        // Solo cambiar hora
                        final timeToUse = selectedTime ?? currentTime;
                        Navigator.of(dialogContext).pop();
                        _handleChangeDate(
                            context, appointment, appointment.date, timeToUse);
                      } else if (isPending && selectedDate != null) {
                        // Cambiar fecha y hora si se seleccionó
                        Navigator.of(dialogContext).pop();
                        final timeToUse = selectedTime ?? currentTime;
                        _handleChangeDate(
                            context,
                            appointment,
                            '${selectedDate!.year}-${selectedDate!.month.toString().padLeft(2, '0')}-${selectedDate!.day.toString().padLeft(2, '0')}',
                            timeToUse);
                      } else {
                        // Mostrar error
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Selecciona una fecha'),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    },
                    child: Text(
                      'Guardar',
                      style: TextStyle(
                        color: Colors.pink.shade600,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            );
          },
        );
      },
    );
  }

  // Manejar el cambio de fecha/hora
  void _handleChangeDate(BuildContext context, Appointment appointment,
      String newDate, TimeOfDay newTime) {
    // Por ahora mostrar mensaje ya que no hay endpoint en el backend
    final newTimeStr =
        '${newTime.hour.toString().padLeft(2, '0')}:${newTime.minute.toString().padLeft(2, '0')}';

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
            'Funcionalidad en desarrollo. Fecha seleccionada: $newDate, Hora: $newTimeStr'),
        duration: const Duration(seconds: 3),
      ),
    );

    // TODO: Cuando se implemente el endpoint en el backend, hacer la llamada aquí
    // Ejemplo:
    // try {
    //   final controller = Get.find<AppointmentsController>();
    //   await controller.updateAppointment(appointment.id, newDate, newTimeStr);
    //   ScaffoldMessenger.of(context).showSnackBar(
    //     const SnackBar(
    //       content: Text('Cita actualizada exitosamente'),
    //       backgroundColor: Colors.green,
    //     ),
    //   );
    // } catch (e) {
    //   ScaffoldMessenger.of(context).showSnackBar(
    //     SnackBar(
    //       content: Text('Error al actualizar: ${e.toString()}'),
    //       backgroundColor: Colors.red,
    //     ),
    //   );
    // }
  }

  // Diálogo inicial para elegir entre crear cita o marcar como no disponible
  void _showOptionDialog(BuildContext context, Appointment? appointment,
      Map<String, dynamic>? timeSlot) {
    String dateStr = '';
    TimeOfDay? timeOfDay;

    if (appointment != null) {
      // Calcular tiempo disponible después de la cita
      timeOfDay = _calculateAvailableTimeAfter(appointment);
      if (timeOfDay == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No hay tiempo disponible después de esta cita hoy'),
            backgroundColor: Colors.orange,
          ),
        );
        return;
      }
      dateStr = appointment.date;
    } else if (timeSlot != null) {
      final day = timeSlot['day'] as DateTime;
      timeOfDay = timeSlot['time'] as TimeOfDay;
      dateStr = DateFormat('yyyy-MM-dd').format(day);
    }

    // Verificar que sea del día actual (para citas y time-offs con horas específicas)
    final date = DateTime.parse(dateStr);
    // Nota: Las vacaciones pueden ser para fechas futuras, así que esta validación se hace en el diálogo específico

    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text('¿Qué deseas hacer?'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading:
                    Icon(Icons.calendar_today, color: Colors.pink.shade600),
                title: const Text('Crear Cita'),
                subtitle: const Text('Agendar una cita con un cliente'),
                onTap: () {
                  Navigator.of(dialogContext).pop();
                  if (appointment != null) {
                    _showCreateQuickAppointmentDialog(context, appointment);
                  } else if (timeSlot != null) {
                    final day = timeSlot['day'] as DateTime;
                    final time = timeSlot['time'] as TimeOfDay;
                    _showCreateQuickAppointmentDialogForTime(
                        context, day, time);
                  }
                },
              ),
              const Divider(),
              ListTile(
                leading: Icon(Icons.block, color: Colors.orange.shade600),
                title: const Text('Marcar como No Disponible'),
                subtitle: const Text('Bloquear este tiempo para descanso'),
                onTap: () {
                  Navigator.of(dialogContext).pop();
                  if (timeOfDay != null) {
                    _showCreateTimeOffDialog(context, date, timeOfDay);
                  }
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(
                'Cancelar',
                style: TextStyle(color: Colors.grey.shade600),
              ),
            ),
          ],
        );
      },
    );
  }

  // Diálogo para crear time-off (vacaciones, descanso, no disponible)
  void _showCreateTimeOffDialog(
      BuildContext context, DateTime date, TimeOfDay? startTime) {
    String? selectedType; // 'vacation', 'break', 'unavailable'
    DateTime? selectedStartDate = date;
    DateTime? selectedEndDate = date; // Para vacaciones
    TimeOfDay? selectedStartTime = startTime;
    TimeOfDay? selectedEndTime;

    // Calcular hora de fin por defecto (1 hora después) si hay hora inicial
    if (startTime != null) {
      final defaultEndHour = (startTime.hour + 1) % 24;
      selectedEndTime =
          TimeOfDay(hour: defaultEndHour, minute: startTime.minute);
    }

    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: const Text('Marcar Tiempo Fuera'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Selector de tipo
                    Text(
                      'Tipo',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [
                        ChoiceChip(
                          label: const Text('Vacaciones'),
                          selected: selectedType == 'vacation',
                          onSelected: (selected) {
                            setState(() {
                              selectedType = 'vacation';
                            });
                          },
                        ),
                        ChoiceChip(
                          label: const Text('Descanso'),
                          selected: selectedType == 'break',
                          onSelected: (selected) {
                            setState(() {
                              selectedType = 'break';
                            });
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Si es vacaciones, mostrar selector de rango de fechas
                    if (selectedType == 'vacation') ...[
                      ListTile(
                        leading: Icon(Icons.calendar_today,
                            color: Colors.pink.shade600),
                        title: const Text('Fecha de inicio'),
                        subtitle: Text(
                          selectedStartDate != null
                              ? DateFormat('dd/MM/yyyy')
                                  .format(selectedStartDate!)
                              : 'Seleccionar fecha',
                        ),
                        onTap: () async {
                          // Para empleados, usar la validación de 4 PM
                          final minDate = _getMinDateForEmployeeModification();
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: selectedStartDate ?? minDate,
                            firstDate: minDate,
                            lastDate:
                                DateTime.now().add(const Duration(days: 365)),
                          );
                          if (picked != null) {
                            setState(() {
                              selectedStartDate = picked;
                              if (selectedEndDate == null ||
                                  selectedEndDate!.isBefore(picked)) {
                                selectedEndDate = picked;
                              }
                            });
                          }
                        },
                      ),
                      const SizedBox(height: 8),
                      ListTile(
                        leading: Icon(Icons.event, color: Colors.pink.shade600),
                        title: const Text('Fecha de fin'),
                        subtitle: Text(
                          selectedEndDate != null
                              ? DateFormat('dd/MM/yyyy')
                                  .format(selectedEndDate!)
                              : 'Seleccionar fecha',
                        ),
                        onTap: () async {
                          if (selectedStartDate == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                    'Primero selecciona la fecha de inicio'),
                                backgroundColor: Colors.orange,
                              ),
                            );
                            return;
                          }
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: selectedEndDate ?? selectedStartDate!,
                            firstDate: selectedStartDate!,
                            lastDate:
                                DateTime.now().add(const Duration(days: 365)),
                          );
                          if (picked != null) {
                            setState(() {
                              selectedEndDate = picked;
                            });
                          }
                        },
                      ),
                    ] else if (selectedType != null) ...[
                      // Para break y unavailable, mostrar fecha y horas
                      Text(
                        'Fecha: ${DateFormat('dd/MM/yyyy').format(selectedStartDate!)}',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey.shade700,
                        ),
                      ),
                      const SizedBox(height: 16),
                      ListTile(
                        leading: Icon(Icons.access_time,
                            color: Colors.pink.shade600),
                        title: const Text('Hora de inicio'),
                        subtitle: Text(
                          selectedStartTime != null
                              ? _formatTimeOfDay(selectedStartTime!)
                              : 'Seleccionar hora',
                        ),
                        onTap: () async {
                          final picked = await showTimePicker(
                            context: context,
                            initialTime: selectedStartTime ?? TimeOfDay.now(),
                            builder: (context, child) {
                              return Theme(
                                data: Theme.of(context).copyWith(
                                  colorScheme: ColorScheme.light(
                                    primary: Colors.pink.shade600,
                                  ),
                                ),
                                child: child!,
                              );
                            },
                          );
                          if (picked != null) {
                            setState(() {
                              selectedStartTime = picked;
                              if (selectedEndTime == null ||
                                  selectedEndTime!.hour < picked.hour ||
                                  (selectedEndTime!.hour == picked.hour &&
                                      selectedEndTime!.minute <=
                                          picked.minute)) {
                                final newEndHour = (picked.hour + 1) % 24;
                                selectedEndTime = TimeOfDay(
                                    hour: newEndHour, minute: picked.minute);
                              }
                            });
                          }
                        },
                      ),
                      const SizedBox(height: 8),
                      ListTile(
                        leading: Icon(Icons.access_time_filled,
                            color: Colors.pink.shade600),
                        title: const Text('Hora de fin'),
                        subtitle: Text(
                          selectedEndTime != null
                              ? _formatTimeOfDay(selectedEndTime!)
                              : 'Seleccionar hora',
                        ),
                        onTap: () async {
                          final picked = await showTimePicker(
                            context: context,
                            initialTime: selectedEndTime ?? TimeOfDay.now(),
                            builder: (context, child) {
                              return Theme(
                                data: Theme.of(context).copyWith(
                                  colorScheme: ColorScheme.light(
                                    primary: Colors.pink.shade600,
                                  ),
                                ),
                                child: child!,
                              );
                            },
                          );
                          if (picked != null) {
                            setState(() {
                              selectedEndTime = picked;
                            });
                          }
                        },
                      ),
                    ],
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: Text(
                    'Cancelar',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                ),
                TextButton(
                  onPressed: (selectedType != null &&
                          ((selectedType == 'vacation' &&
                                  selectedStartDate != null &&
                                  selectedEndDate != null) ||
                              (selectedType != 'vacation' &&
                                  selectedStartTime != null &&
                                  selectedEndTime != null)))
                      ? () async {
                          try {
                            final storageService = Get.find<StorageService>();
                            final userId = await storageService.getUserId();

                            if (userId == null) {
                              throw Exception(
                                  'No se pudo obtener el ID del usuario');
                            }

                            final appointmentRepository =
                                AppointmentRepository();

                            if (selectedType == 'vacation') {
                              // Para vacaciones, crear un appointment por cada día
                              DateTime currentDate = selectedStartDate!;
                              int daysCreated = 0;

                              while (!currentDate.isAfter(selectedEndDate!)) {
                                final dateStr = DateFormat('yyyy-MM-dd')
                                    .format(currentDate);
                                await appointmentRepository.createAppointment(
                                  staffId: userId,
                                  date: dateStr,
                                  startTime: '00:00', // Día completo
                                  endTime: '23:59', // Día completo
                                  timeOffType: 'vacation',
                                  notes: 'Vacaciones',
                                );
                                daysCreated++;
                                currentDate =
                                    currentDate.add(const Duration(days: 1));
                              }

                              Navigator.of(dialogContext).pop();

                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                      'Vacaciones marcadas exitosamente ($daysCreated días)'),
                                  backgroundColor: Colors.green,
                                ),
                              );
                            } else {
                              // Para descanso, crear un appointment con horas específicas
                              final dateStr = DateFormat('yyyy-MM-dd')
                                  .format(selectedStartDate!);
                              final startTimeStr =
                                  '${selectedStartTime!.hour.toString().padLeft(2, '0')}:${selectedStartTime!.minute.toString().padLeft(2, '0')}';
                              final endTimeStr =
                                  '${selectedEndTime!.hour.toString().padLeft(2, '0')}:${selectedEndTime!.minute.toString().padLeft(2, '0')}';

                              await appointmentRepository.createAppointment(
                                staffId: userId,
                                date: dateStr,
                                startTime: startTimeStr,
                                endTime: endTimeStr,
                                timeOffType:
                                    'break', // Siempre usar 'break' para descanso
                                notes: 'Descanso',
                              );

                              Navigator.of(dialogContext).pop();

                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content:
                                      Text('Descanso marcado exitosamente'),
                                  backgroundColor: Colors.green,
                                ),
                              );
                            }

                            // Refrescar citas y time-offs
                            final appointmentsController =
                                Get.find<AppointmentsController>();
                            await appointmentsController.refreshAppointments();
                            await _loadTimeOffs();
                          } catch (e) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                    'Error: ${ErrorHandler.getErrorMessage(e)}'),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        }
                      : null,
                  child: Text(
                    'Guardar',
                    style: TextStyle(color: Colors.pink.shade600),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // Calcular el tiempo libre disponible después de una cita
  // Usa el tiempo REAL de los servicios (suma de duration_min), no el tiempo reservado
  TimeOfDay? _calculateAvailableTimeAfter(Appointment appointment) {
    try {
      // Parsear la hora de inicio de la cita
      final startParts = appointment.startTime.split(':');
      final startHour = int.parse(startParts[0]);
      final startMinute = startParts.length > 1 ? int.parse(startParts[1]) : 0;

      // Calcular la duración real de los servicios (suma de duration_min)
      int totalDurationMinutes = 0;
      if (appointment.appointmentServices != null &&
          appointment.appointmentServices!.isNotEmpty) {
        for (final aptService in appointment.appointmentServices!) {
          final service = aptService['service'];
          if (service != null && service['duration_min'] != null) {
            totalDurationMinutes += (service['duration_min'] as num).toInt();
          }
        }
      }

      // Si no hay servicios o no se puede calcular la duración, usar el tiempo reservado como fallback
      if (totalDurationMinutes == 0) {
        // Fallback: usar el tiempo reservado
        final endParts = appointment.endTime.split(':');
        final endHour = int.parse(endParts[0]);
        final endMinute = endParts.length > 1 ? int.parse(endParts[1]) : 0;

        // Asegurar que no exceda las 23:59
        if (endHour >= 24) {
          return null;
        }

        return TimeOfDay(hour: endHour, minute: endMinute);
      }

      // Calcular el tiempo real de finalización (inicio + duración real)
      final startTotalMinutes = startHour * 60 + startMinute;
      final realEndTotalMinutes = startTotalMinutes + totalDurationMinutes;
      final realEndHour = realEndTotalMinutes ~/ 60;
      final realEndMinute = realEndTotalMinutes % 60;

      // Asegurar que no exceda las 23:59
      if (realEndHour >= 24) {
        return null; // No hay tiempo disponible hoy
      }

      // Devolver el tiempo real de finalización (no el siguiente bloque de hora)
      return TimeOfDay(hour: realEndHour, minute: realEndMinute);
    } catch (e) {
      print('Error calculando tiempo disponible después de la cita: $e');
      return null;
    }
  }

  // Obtener lista de clientes
  Future<List<Map<String, dynamic>>> _getCustomers() async {
    try {
      final dio = ApiClient.dio;
      final response = await dio.get('/customers');

      if (response.data is List) {
        return (response.data as List).cast<Map<String, dynamic>>();
      }

      if (response.data['data'] != null) {
        return (response.data['data'] as List).cast<Map<String, dynamic>>();
      }

      return [];
    } catch (e) {
      print('Error obteniendo clientes: $e');
      return [];
    }
  }

  // Crear nuevo cliente
  Future<Map<String, dynamic>?> _createCustomer({
    required String name,
    String? email,
    String? phone,
    String? password,
  }) async {
    try {
      final dio = ApiClient.dio;

      // Obtener el business_code del empleado actual
      String? businessCode;
      try {
        final meResponse = await dio.get(ApiConstants.me);
        final userData = meResponse.data;
        if (userData['business'] != null &&
            userData['business']['code'] != null) {
          businessCode = userData['business']['code'] as String;
        }
      } catch (e) {
        print('Error obteniendo business_code: $e');
      }

      final response = await dio.post(
        ApiConstants.register,
        data: {
          'name': name,
          'password': password ?? 'temp123', // Contraseña temporal
          if (businessCode != null && businessCode.isNotEmpty)
            'business_code': businessCode,
          if (email != null && email.isNotEmpty) 'email': email,
          if (phone != null && phone.isNotEmpty) 'phone': phone,
          'is_temporary': true, // Cliente creado por empleado
        },
      );

      if (response.data['user'] != null) {
        return response.data['user'] as Map<String, dynamic>;
      }

      return null;
    } catch (e) {
      print('Error creando cliente: $e');
      return null;
    }
  }

  // Mostrar diálogo para crear cita rápida
  void _showCreateQuickAppointmentDialog(
      BuildContext context, Appointment appointment) async {
    // Calcular tiempo disponible después de la cita
    final availableTime = _calculateAvailableTimeAfter(appointment);

    if (availableTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No hay tiempo disponible después de esta cita hoy'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    // Verificar que la cita sea del día actual
    final today = DateTime.now();
    final appointmentDate = DateTime.parse(appointment.date);
    if (appointmentDate.year != today.year ||
        appointmentDate.month != today.month ||
        appointmentDate.day != today.day) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Solo puedes crear citas rápidas para el día actual'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    // Cargar clientes y servicios
    final customers = await _getCustomers();

    // Obtener servicios del empleado (solo los que puede realizar)
    List<Service> services = [];
    try {
      final storageService = Get.find<StorageService>();
      final userId = await storageService.getUserId();

      if (userId != null) {
        final dio = ApiClient.dio;
        final response = await dio.get(ApiConstants.me);
        final userData = response.data;

        // Si el usuario tiene staff_services, usar solo esos servicios
        if (userData['staff_services'] != null &&
            userData['staff_services'] is List) {
          final staffServices = (userData['staff_services'] as List)
              .map((json) => Service.fromJson(json))
              .toList();
          services = staffServices;
        } else {
          // Si no hay staff_services, cargar todos los servicios
          final serviceRepository = ServiceRepository();
          services = await serviceRepository.getServices();
        }
      } else {
        // Si no hay userId, cargar todos los servicios
        final serviceRepository = ServiceRepository();
        services = await serviceRepository.getServices();
      }
    } catch (e) {
      print('Error obteniendo servicios del empleado: $e');
      // Si hay error, intentar cargar todos los servicios
      final serviceRepository = ServiceRepository();
      services = await serviceRepository.getServices();
    }

    if (services.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No hay servicios disponibles'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Variables del estado del diálogo
    Map<String, dynamic>? selectedCustomer;
    Service? selectedService;
    TimeOfDay selectedTime = availableTime;
    // Si no hay clientes, automáticamente crear nuevo cliente
    bool isCreatingNewCustomer = customers.isEmpty;
    final nameController = TextEditingController();
    final emailController = TextEditingController();
    final phoneController = TextEditingController();
    bool isLoading = false;

    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: const Text('Crear Cita Rápida'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Información del tiempo disponible
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.green.shade50,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.info_outline,
                              color: Colors.green.shade700, size: 20),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Tiempo disponible después de la cita: ${availableTime.hour.toString().padLeft(2, '0')}:${availableTime.minute.toString().padLeft(2, '0')}',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.green.shade700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Selector: Cliente existente o nuevo (solo si hay clientes disponibles)
                    if (customers.isNotEmpty) ...[
                      Text(
                        'Cliente',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey.shade700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: ChoiceChip(
                              label: const Text('Cliente Existente'),
                              selected: !isCreatingNewCustomer,
                              onSelected: (selected) {
                                setState(() {
                                  isCreatingNewCustomer = false;
                                  selectedCustomer = null;
                                });
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: ChoiceChip(
                              label: const Text('Nuevo Cliente'),
                              selected: isCreatingNewCustomer,
                              onSelected: (selected) {
                                setState(() {
                                  isCreatingNewCustomer = true;
                                  selectedCustomer = null;
                                });
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                    ] else ...[
                      // Si no hay clientes, mostrar solo el título
                      Text(
                        'Cliente',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey.shade700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Crear nuevo cliente',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Selector de cliente existente o formulario de nuevo cliente
                    if (!isCreatingNewCustomer && customers.isNotEmpty) ...[
                      // Campo de búsqueda con autocompletado
                      Autocomplete<Map<String, dynamic>>(
                        optionsBuilder: (TextEditingValue textEditingValue) {
                          if (textEditingValue.text.isEmpty) {
                            return const Iterable<Map<String, dynamic>>.empty();
                          }
                          final searchText =
                              textEditingValue.text.toLowerCase();
                          return customers.where((customer) {
                            final name = (customer['name'] ?? '')
                                .toString()
                                .toLowerCase();
                            final email = (customer['email'] ?? '')
                                .toString()
                                .toLowerCase();
                            final phone = (customer['phone'] ?? '')
                                .toString()
                                .toLowerCase();
                            return name.contains(searchText) ||
                                email.contains(searchText) ||
                                phone.contains(searchText);
                          });
                        },
                        displayStringForOption:
                            (Map<String, dynamic> customer) {
                          return customer['name'] ?? 'Sin nombre';
                        },
                        onSelected: (Map<String, dynamic> customer) {
                          setState(() {
                            selectedCustomer = customer;
                          });
                        },
                        fieldViewBuilder: (
                          BuildContext context,
                          TextEditingController textEditingController,
                          FocusNode focusNode,
                          VoidCallback onFieldSubmitted,
                        ) {
                          return TextField(
                            controller: textEditingController,
                            focusNode: focusNode,
                            decoration: InputDecoration(
                              labelText: 'Buscar Cliente',
                              hintText: 'Escribe el nombre, email o teléfono',
                              prefixIcon: const Icon(Icons.search),
                              border: const OutlineInputBorder(),
                            ),
                            onEditingComplete: onFieldSubmitted,
                          );
                        },
                        optionsViewBuilder: (
                          BuildContext context,
                          AutocompleteOnSelected<Map<String, dynamic>>
                              onSelected,
                          Iterable<Map<String, dynamic>> options,
                        ) {
                          return Align(
                            alignment: Alignment.topLeft,
                            child: Material(
                              elevation: 4.0,
                              borderRadius: BorderRadius.circular(8),
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxHeight: 300,
                                ),
                                child: ListView.builder(
                                  padding: EdgeInsets.zero,
                                  shrinkWrap: true,
                                  itemCount: options.length,
                                  itemBuilder:
                                      (BuildContext context, int index) {
                                    final customer = options.elementAt(index);
                                    final isSelected =
                                        selectedCustomer?['id'] ==
                                            customer['id'];
                                    return InkWell(
                                      onTap: () {
                                        onSelected(customer);
                                        setState(() {
                                          selectedCustomer = customer;
                                        });
                                      },
                                      child: ListTile(
                                        dense: true,
                                        title: Text(
                                          customer['name'] ?? 'Sin nombre',
                                          style: const TextStyle(fontSize: 14),
                                        ),
                                        subtitle: customer['email'] != null
                                            ? Text(
                                                customer['email'] ?? '',
                                                style: const TextStyle(
                                                    fontSize: 12),
                                              )
                                            : customer['phone'] != null
                                                ? Text(
                                                    customer['phone'] ?? '',
                                                    style: const TextStyle(
                                                        fontSize: 12),
                                                  )
                                                : null,
                                        selected: isSelected,
                                        selectedTileColor: Colors.blue.shade50,
                                        trailing: isSelected
                                            ? Icon(Icons.check_circle,
                                                color: Colors.blue.shade700,
                                                size: 20)
                                            : null,
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ] else ...[
                      TextField(
                        controller: nameController,
                        decoration: const InputDecoration(
                          labelText: 'Nombre *',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: emailController,
                        decoration: const InputDecoration(
                          labelText: 'Email',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.emailAddress,
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: phoneController,
                        decoration: const InputDecoration(
                          labelText: 'Teléfono',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.phone,
                      ),
                    ],

                    const SizedBox(height: 16),

                    // Selector de servicio
                    Text(
                      'Servicio',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<Service>(
                      decoration: const InputDecoration(
                        labelText: 'Seleccionar Servicio',
                        border: OutlineInputBorder(),
                      ),
                      value: selectedService,
                      items: services.map((service) {
                        return DropdownMenuItem<Service>(
                          value: service,
                          child: Text(service.name),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          selectedService = value;
                        });
                      },
                    ),

                    const SizedBox(height: 16),

                    // Selector de hora
                    Text(
                      'Hora',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ListTile(
                      leading:
                          Icon(Icons.access_time, color: Colors.blue.shade600),
                      title: const Text('Hora de inicio'),
                      subtitle: Text(
                        _formatTimeOfDay(selectedTime),
                      ),
                      onTap: () async {
                        final picked = await showTimePicker(
                          context: context,
                          initialTime: selectedTime,
                          builder: (context, child) {
                            return Theme(
                              data: Theme.of(context).copyWith(
                                colorScheme: ColorScheme.light(
                                  primary: Colors.blue.shade600,
                                ),
                              ),
                              child: child!,
                            );
                          },
                        );
                        if (picked != null) {
                          setState(() {
                            selectedTime = picked;
                          });
                        }
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isLoading
                      ? null
                      : () => Navigator.of(dialogContext).pop(),
                  child: Text(
                    'Cancelar',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                ),
                TextButton(
                  onPressed: isLoading
                      ? null
                      : () async {
                          // Validaciones
                          if (isCreatingNewCustomer) {
                            if (nameController.text.trim().isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('El nombre es requerido'),
                                  backgroundColor: Colors.red,
                                ),
                              );
                              return;
                            }
                          } else {
                            if (selectedCustomer == null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Selecciona un cliente'),
                                  backgroundColor: Colors.red,
                                ),
                              );
                              return;
                            }
                          }

                          if (selectedService == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Selecciona un servicio'),
                                backgroundColor: Colors.red,
                              ),
                            );
                            return;
                          }

                          setState(() {
                            isLoading = true;
                          });

                          try {
                            // Crear cliente si es nuevo
                            Map<String, dynamic>? customerToUse =
                                selectedCustomer;
                            if (isCreatingNewCustomer) {
                              final newCustomer = await _createCustomer(
                                name: nameController.text.trim(),
                                email: emailController.text.trim().isNotEmpty
                                    ? emailController.text.trim()
                                    : null,
                                phone: phoneController.text.trim().isNotEmpty
                                    ? phoneController.text.trim()
                                    : null,
                              );
                              if (newCustomer == null) {
                                throw Exception('Error al crear el cliente');
                              }
                              customerToUse = newCustomer;
                            }

                            // Obtener el ID del cliente
                            final customerId = customerToUse!['id'] as String;

                            // Obtener el ID del empleado actual
                            final storageService = Get.find<StorageService>();
                            final employeeId = await storageService.getUserId();

                            // Crear la cita directamente con el API para incluir el user_id
                            final dio = ApiClient.dio;
                            final todayStr =
                                '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
                            final timeStr =
                                '${selectedTime.hour.toString().padLeft(2, '0')}:${selectedTime.minute.toString().padLeft(2, '0')}';

                            // Crear la cita con el user_id del cliente
                            await dio.post(
                              ApiConstants.appointments,
                              data: {
                                'provider_user_id': employeeId!,
                                'user_id': customerId, // ID del cliente
                                'date': todayStr,
                                'start_time': timeStr,
                                'service_ids': [selectedService!.id],
                              },
                            );

                            // Cerrar diálogo
                            Navigator.of(dialogContext).pop();

                            // Mostrar mensaje de éxito
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Cita creada exitosamente'),
                                backgroundColor: Colors.green,
                              ),
                            );

                            // Refrescar citas
                            final appointmentsController =
                                Get.find<AppointmentsController>();
                            await appointmentsController.refreshAppointments();
                          } catch (e) {
                            setState(() {
                              isLoading = false;
                            });
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                    'Error al crear la cita: ${ErrorHandler.getErrorMessage(e)}'),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        },
                  child: isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(
                          'Crear Cita',
                          style: TextStyle(
                            color: Colors.green.shade600,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ],
            );
          },
        );
      },
    ).then((_) {
      // Limpiar controllers
      nameController.dispose();
      emailController.dispose();
      phoneController.dispose();
    });
  }

  // Mostrar diálogo para crear cita en hora vacía
  void _showCreateQuickAppointmentDialogForTime(
      BuildContext context, DateTime day, TimeOfDay availableTime) async {
    // Validar que el empleado pueda crear citas para este día (después de las 4 PM, solo día siguiente)
    final dayDate = DateTime(day.year, day.month, day.day);
    if (!_isDateValidForEmployeeModification(dayDate)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Después de las 4 PM, solo puedes crear citas del día siguiente en adelante.',
          ),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    // Cargar clientes y servicios
    final customers = await _getCustomers();

    // Obtener servicios del empleado (solo los que puede realizar)
    List<Service> services = [];
    try {
      final storageService = Get.find<StorageService>();
      final userId = await storageService.getUserId();

      if (userId != null) {
        final dio = ApiClient.dio;
        final response = await dio.get(ApiConstants.me);
        final userData = response.data;

        // Si el usuario tiene staff_services, usar solo esos servicios
        if (userData['staff_services'] != null &&
            userData['staff_services'] is List) {
          final staffServices = (userData['staff_services'] as List)
              .map((json) => Service.fromJson(json))
              .toList();
          services = staffServices;
        } else {
          // Si no hay staff_services, cargar todos los servicios
          final serviceRepository = ServiceRepository();
          services = await serviceRepository.getServices();
        }
      } else {
        // Si no hay userId, cargar todos los servicios
        final serviceRepository = ServiceRepository();
        services = await serviceRepository.getServices();
      }
    } catch (e) {
      print('Error obteniendo servicios del empleado: $e');
      // Si hay error, intentar cargar todos los servicios
      final serviceRepository = ServiceRepository();
      services = await serviceRepository.getServices();
    }

    if (services.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No hay servicios disponibles'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Variables del estado del diálogo
    Map<String, dynamic>? selectedCustomer;
    Service? selectedService;
    TimeOfDay selectedTime = availableTime;
    // Si no hay clientes, automáticamente crear nuevo cliente
    bool isCreatingNewCustomer = customers.isEmpty;
    final nameController = TextEditingController();
    final emailController = TextEditingController();
    final phoneController = TextEditingController();
    bool isLoading = false;

    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: const Text('Crear Cita Rápida'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Selector: Cliente existente o nuevo (solo si hay clientes disponibles)
                    if (customers.isNotEmpty) ...[
                      Text(
                        'Cliente',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey.shade700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: ChoiceChip(
                              label: const Text('Cliente Existente'),
                              selected: !isCreatingNewCustomer,
                              onSelected: (selected) {
                                setState(() {
                                  isCreatingNewCustomer = false;
                                  selectedCustomer = null;
                                });
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: ChoiceChip(
                              label: const Text('Nuevo Cliente'),
                              selected: isCreatingNewCustomer,
                              onSelected: (selected) {
                                setState(() {
                                  isCreatingNewCustomer = true;
                                  selectedCustomer = null;
                                });
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                    ] else ...[
                      // Si no hay clientes, mostrar solo el título
                      Text(
                        'Cliente',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey.shade700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Crear nuevo cliente',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Selector de cliente existente o formulario de nuevo cliente
                    if (!isCreatingNewCustomer && customers.isNotEmpty) ...[
                      // Campo de búsqueda con autocompletado
                      Autocomplete<Map<String, dynamic>>(
                        optionsBuilder: (TextEditingValue textEditingValue) {
                          if (textEditingValue.text.isEmpty) {
                            return const Iterable<Map<String, dynamic>>.empty();
                          }
                          final searchText =
                              textEditingValue.text.toLowerCase();
                          return customers.where((customer) {
                            final name = (customer['name'] ?? '')
                                .toString()
                                .toLowerCase();
                            final email = (customer['email'] ?? '')
                                .toString()
                                .toLowerCase();
                            final phone = (customer['phone'] ?? '')
                                .toString()
                                .toLowerCase();
                            return name.contains(searchText) ||
                                email.contains(searchText) ||
                                phone.contains(searchText);
                          });
                        },
                        displayStringForOption:
                            (Map<String, dynamic> customer) {
                          return customer['name'] ?? 'Sin nombre';
                        },
                        onSelected: (Map<String, dynamic> customer) {
                          setState(() {
                            selectedCustomer = customer;
                          });
                        },
                        fieldViewBuilder: (
                          BuildContext context,
                          TextEditingController textEditingController,
                          FocusNode focusNode,
                          VoidCallback onFieldSubmitted,
                        ) {
                          return TextField(
                            controller: textEditingController,
                            focusNode: focusNode,
                            decoration: InputDecoration(
                              labelText: 'Buscar Cliente',
                              hintText: 'Escribe el nombre, email o teléfono',
                              prefixIcon: const Icon(Icons.search),
                              border: const OutlineInputBorder(),
                            ),
                            onEditingComplete: onFieldSubmitted,
                          );
                        },
                        optionsViewBuilder: (
                          BuildContext context,
                          AutocompleteOnSelected<Map<String, dynamic>>
                              onSelected,
                          Iterable<Map<String, dynamic>> options,
                        ) {
                          return Align(
                            alignment: Alignment.topLeft,
                            child: Material(
                              elevation: 4.0,
                              borderRadius: BorderRadius.circular(8),
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxHeight: 300,
                                ),
                                child: ListView.builder(
                                  padding: EdgeInsets.zero,
                                  shrinkWrap: true,
                                  itemCount: options.length,
                                  itemBuilder:
                                      (BuildContext context, int index) {
                                    final customer = options.elementAt(index);
                                    final isSelected =
                                        selectedCustomer?['id'] ==
                                            customer['id'];
                                    return InkWell(
                                      onTap: () {
                                        onSelected(customer);
                                        setState(() {
                                          selectedCustomer = customer;
                                        });
                                      },
                                      child: ListTile(
                                        dense: true,
                                        title: Text(
                                          customer['name'] ?? 'Sin nombre',
                                          style: const TextStyle(fontSize: 14),
                                        ),
                                        subtitle: customer['email'] != null
                                            ? Text(
                                                customer['email'] ?? '',
                                                style: const TextStyle(
                                                    fontSize: 12),
                                              )
                                            : customer['phone'] != null
                                                ? Text(
                                                    customer['phone'] ?? '',
                                                    style: const TextStyle(
                                                        fontSize: 12),
                                                  )
                                                : null,
                                        selected: isSelected,
                                        selectedTileColor: Colors.blue.shade50,
                                        trailing: isSelected
                                            ? Icon(Icons.check_circle,
                                                color: Colors.blue.shade700,
                                                size: 20)
                                            : null,
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ] else ...[
                      TextField(
                        controller: nameController,
                        decoration: const InputDecoration(
                          labelText: 'Nombre *',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: emailController,
                        decoration: const InputDecoration(
                          labelText: 'Email',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.emailAddress,
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: phoneController,
                        decoration: const InputDecoration(
                          labelText: 'Teléfono',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.phone,
                      ),
                    ],

                    const SizedBox(height: 16),

                    // Selector de servicio
                    Text(
                      'Servicio',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<Service>(
                      decoration: const InputDecoration(
                        labelText: 'Seleccionar Servicio',
                        border: OutlineInputBorder(),
                      ),
                      value: selectedService,
                      items: services.map((service) {
                        return DropdownMenuItem<Service>(
                          value: service,
                          child: Text(service.name),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          selectedService = value;
                        });
                      },
                    ),

                    const SizedBox(height: 16),

                    // Selector de hora
                    Text(
                      'Hora',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ListTile(
                      leading:
                          Icon(Icons.access_time, color: Colors.blue.shade600),
                      title: const Text('Hora de inicio'),
                      subtitle: Text(
                        _formatTimeOfDay(selectedTime),
                      ),
                      onTap: () async {
                        final picked = await showTimePicker(
                          context: context,
                          initialTime: selectedTime,
                          builder: (context, child) {
                            return Theme(
                              data: Theme.of(context).copyWith(
                                colorScheme: ColorScheme.light(
                                  primary: Colors.blue.shade600,
                                ),
                              ),
                              child: child!,
                            );
                          },
                        );
                        if (picked != null) {
                          setState(() {
                            selectedTime = picked;
                          });
                        }
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isLoading
                      ? null
                      : () => Navigator.of(dialogContext).pop(),
                  child: Text(
                    'Cancelar',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                ),
                TextButton(
                  onPressed: isLoading
                      ? null
                      : () async {
                          // Validaciones
                          if (isCreatingNewCustomer) {
                            if (nameController.text.trim().isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('El nombre es requerido'),
                                  backgroundColor: Colors.red,
                                ),
                              );
                              return;
                            }
                          } else {
                            if (selectedCustomer == null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Selecciona un cliente'),
                                  backgroundColor: Colors.red,
                                ),
                              );
                              return;
                            }
                          }

                          if (selectedService == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Selecciona un servicio'),
                                backgroundColor: Colors.red,
                              ),
                            );
                            return;
                          }

                          setState(() {
                            isLoading = true;
                          });

                          try {
                            // Crear cliente si es nuevo
                            Map<String, dynamic>? customerToUse =
                                selectedCustomer;
                            if (isCreatingNewCustomer) {
                              final newCustomer = await _createCustomer(
                                name: nameController.text.trim(),
                                email: emailController.text.trim().isNotEmpty
                                    ? emailController.text.trim()
                                    : null,
                                phone: phoneController.text.trim().isNotEmpty
                                    ? phoneController.text.trim()
                                    : null,
                              );
                              if (newCustomer == null) {
                                throw Exception('Error al crear el cliente');
                              }
                              customerToUse = newCustomer;
                            }

                            // Obtener el ID del empleado actual
                            final storageService = Get.find<StorageService>();
                            final employeeId = await storageService.getUserId();

                            // Crear la cita
                            final dio = ApiClient.dio;
                            final dateStr =
                                DateFormat('yyyy-MM-dd').format(day);
                            final timeStr =
                                '${selectedTime.hour.toString().padLeft(2, '0')}:${selectedTime.minute.toString().padLeft(2, '0')}';

                            await dio.post(
                              ApiConstants.appointments,
                              data: {
                                'provider_user_id': employeeId,
                                'user_id': customerToUse!['id'],
                                'date': dateStr,
                                'start_time': timeStr,
                                'service_ids': [selectedService!.id],
                              },
                            );

                            // Cerrar diálogo
                            Navigator.of(dialogContext).pop();

                            // Mostrar mensaje de éxito
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Cita creada exitosamente'),
                                backgroundColor: Colors.green,
                              ),
                            );

                            // Refrescar citas
                            final appointmentsController =
                                Get.find<AppointmentsController>();
                            await appointmentsController.refreshAppointments();
                          } catch (e) {
                            setState(() {
                              isLoading = false;
                            });
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                    'Error al crear la cita: ${ErrorHandler.getErrorMessage(e)}'),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        },
                  child: isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(
                          'Crear Cita',
                          style: TextStyle(
                            color: Colors.green.shade600,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ],
            );
          },
        );
      },
    ).then((_) {
      // Limpiar controllers
      nameController.dispose();
      emailController.dispose();
      phoneController.dispose();
    });
  }

  // Vista de inicio para clientes
  Widget _buildCustomerHome(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const SizedBox(height: 20),
        Text(
          'Bienvenida',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Colors.pink.shade700,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          '¿Qué te gustaría hacer hoy?',
          style: TextStyle(
            fontSize: 16,
            color: Colors.grey.shade600,
          ),
        ),
        const SizedBox(height: 32),
        _buildMenuCard(
          context,
          icon: Icons.calendar_today,
          title: 'Agendar Cita',
          subtitle: 'Reservar un servicio',
          gradient: [Colors.pink.shade400, Colors.purple.shade400],
          onTap: () => Get.toNamed(AppRoutes.booking),
        ),
      ],
    );
  }

  // Helper function to check if date is valid for employee modifications
  // After 4 PM, employees can only modify schedules for the next day onwards
  bool _isDateValidForEmployeeModification(DateTime date) {
    final now = DateTime.now();
    final currentHour = now.hour;

    // Normalizar las fechas a solo día (sin hora)
    final today = DateTime(now.year, now.month, now.day);
    final targetDate = DateTime(date.year, date.month, date.day);

    // If it's after 4 PM (16:00), only allow modifications for next day onwards
    if (currentHour >= 16) {
      // Si la fecha es hoy, retornar false (no permitir)
      if (targetDate.isAtSameMomentAs(today)) {
        return false;
      }
      // Permitir solo si es mañana o después
      return targetDate.isAfter(today);
    }

    // Before 4 PM, allow modifications for today onwards
    return targetDate.isAfter(today.subtract(const Duration(days: 1))) ||
        targetDate.isAtSameMomentAs(today);
  }

  // Get the minimum date allowed for employee modifications
  DateTime _getMinDateForEmployeeModification() {
    final now = DateTime.now();
    final currentHour = now.hour;

    // If it's after 4 PM, minimum date is tomorrow
    if (currentHour >= 16) {
      return DateTime(now.year, now.month, now.day + 1);
    }

    // Before 4 PM, minimum date is today
    return DateTime(now.year, now.month, now.day);
  }
}

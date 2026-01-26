import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../controllers/booking/booking_controller.dart';
import '../../../core/constants/api_constants.dart';
import '../../../data/models/service/service.dart';
import '../../../data/models/payment_method/payment_method.dart';
import '../../../core/utils/card_validator.dart';

// Formateador para fecha de expiración MM/AA
class _ExpiryDateFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    try {
      // Si el texto nuevo está vacío, permitir borrar
      if (newValue.text.isEmpty) {
        return const TextEditingValue(
          text: '',
          selection: TextSelection.collapsed(offset: 0),
        );
      }

      // Limpiar el texto, solo números
      final text = newValue.text.replaceAll(RegExp(r'[^\d]'), '');

      // Si después de limpiar está vacío, retornar vacío
      if (text.isEmpty) {
        return const TextEditingValue(
          text: '',
          selection: TextSelection.collapsed(offset: 0),
        );
      }

      // Limitar a máximo 4 dígitos
      final limitedText = text.length > 4 ? text.substring(0, 4) : text;

      // Si tiene 1 dígito, solo mostrar el dígito
      if (limitedText.length == 1) {
        final digit = int.tryParse(limitedText) ?? 0;
        // Si es mayor a 1, no permitir (meses válidos: 01-12)
        if (digit > 1) {
          return oldValue;
        }
        return TextEditingValue(
          text: limitedText,
          selection: TextSelection.collapsed(offset: limitedText.length),
        );
      }

      // Si tiene 2 dígitos, validar mes
      if (limitedText.length == 2) {
        final monthInt = int.tryParse(limitedText) ?? 0;
        // Validar que el mes sea válido (01-12)
        if (monthInt > 12 || monthInt < 1) {
          return oldValue; // No permitir meses inválidos
        }
        return TextEditingValue(
          text: limitedText,
          selection: TextSelection.collapsed(offset: limitedText.length),
        );
      }

      // Si tiene 3 o más dígitos, formatear como MM/AA
      final month = limitedText.substring(0, 2);
      final monthInt = int.tryParse(month) ?? 0;

      // Validar mes (01-12)
      if (monthInt > 12 || monthInt < 1) {
        return oldValue; // No permitir meses inválidos
      }

      // Extraer año (máximo 2 dígitos)
      final year = limitedText.length > 2 ? limitedText.substring(2) : '';

      // Formatear como MM/AA
      final formatted = '$month/$year';

      // Calcular posición del cursor (al final del texto formateado)
      final cursorPosition = formatted.length;

      return TextEditingValue(
        text: formatted,
        selection: TextSelection.collapsed(
          offset: cursorPosition > formatted.length
              ? formatted.length
              : cursorPosition,
        ),
      );
    } catch (e) {
      // Si hay algún error, retornar el valor anterior para evitar crashes
      return oldValue;
    }
  }
}

class BookingView extends StatelessWidget {
  const BookingView({super.key});

  String _formatDate(DateTime date) {
    const weekdays = [
      'Domingo',
      'Lunes',
      'Martes',
      'Miércoles',
      'Jueves',
      'Viernes',
      'Sábado'
    ];
    const months = [
      'enero',
      'febrero',
      'marzo',
      'abril',
      'mayo',
      'junio',
      'julio',
      'agosto',
      'septiembre',
      'octubre',
      'noviembre',
      'diciembre'
    ];

    final weekday = weekdays[date.weekday % 7];
    final day = date.day;
    final month = months[date.month - 1];
    final year = date.year;

    return '$weekday, $day de $month de $year';
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<BookingController>();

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
                  children: [
                    IconButton(
                      icon: Icon(Icons.close, color: Colors.pink.shade600),
                      onPressed: () {
                        controller.reset();
                        Get.back();
                      },
                    ),
                    Expanded(
                      child: Text(
                        'Agendar Cita',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.pink.shade700,
                          letterSpacing: 0.5,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(
                        width: 48), // Balance para el botón de cerrar
                  ],
                ),
              ),
              Expanded(
                child: Obx(() {
                  return Stepper(
                    currentStep: controller.currentStep.value,
                    onStepContinue: controller.nextStep,
                    onStepCancel: controller.previousStep,
                    controlsBuilder: (context, details) {
                      // En el paso 2 (agregar más servicios), no mostrar los botones del Stepper
                      // porque los botones están en el contenido del step
                      if (details.stepIndex == 2) {
                        return const SizedBox.shrink();
                      }

                      return Obx(() => Padding(
                            padding: const EdgeInsets.only(top: 24),
                            child: Row(
                              children: [
                                if (details.stepIndex > 0)
                                  Expanded(
                                    child: OutlinedButton(
                                      onPressed: controller.isLoading.value
                                          ? null
                                          : details.onStepCancel,
                                      style: OutlinedButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 16),
                                        side: BorderSide(
                                            color: Colors.pink.shade300,
                                            width: 2),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(16),
                                        ),
                                      ),
                                      child: Text(
                                        'Atrás',
                                        style: TextStyle(
                                          color: Colors.pink.shade600,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                    ),
                                  ),
                                if (details.stepIndex > 0)
                                  const SizedBox(width: 12),
                                Expanded(
                                  flex: details.stepIndex > 0 ? 1 : 1,
                                  child: Container(
                                    height: 56,
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                        colors: [
                                          Colors.pink.shade400,
                                          Colors.purple.shade400,
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(16),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.pink.shade300,
                                          blurRadius: 15,
                                          offset: const Offset(0, 8),
                                        ),
                                      ],
                                    ),
                                    child: ElevatedButton(
                                      onPressed: controller.isLoading.value
                                          ? null
                                          : details.onStepContinue,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.transparent,
                                        shadowColor: Colors.transparent,
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(16),
                                        ),
                                      ),
                                      child: controller.isLoading.value
                                          ? const SizedBox(
                                              height: 24,
                                              width: 24,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                                valueColor:
                                                    AlwaysStoppedAnimation<
                                                        Color>(Colors.white),
                                              ),
                                            )
                                          : Text(
                                              details.stepIndex == 5
                                                  ? 'Confirmar'
                                                  : 'Siguiente',
                                              style: const TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.white,
                                                letterSpacing: 0.5,
                                              ),
                                            ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ));
                    },
                    steps: [
                      // Paso 0: Seleccionar servicio
                      Step(
                        title: Text(
                          'Servicio',
                          style: TextStyle(
                            color: controller.currentStep.value >= 0
                                ? Colors.pink.shade700
                                : Colors.grey.shade600,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        content: _buildServiceSelection(controller),
                        isActive: controller.currentStep.value >= 0,
                        state: controller.currentStep.value > 0
                            ? StepState.complete
                            : StepState.indexed,
                      ),
                      // Paso 1: Seleccionar empleado
                      Step(
                        title: Text(
                          'Empleado',
                          style: TextStyle(
                            color: controller.currentStep.value >= 1
                                ? Colors.pink.shade700
                                : Colors.grey.shade600,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        content: _buildProviderSelection(controller),
                        isActive: controller.currentStep.value >= 1,
                        state: controller.currentStep.value > 1
                            ? StepState.complete
                            : StepState.indexed,
                      ),
                      // Paso 2: ¿Agregar más servicios?
                      Step(
                        title: Text(
                          'Más Servicios',
                          style: TextStyle(
                            color: controller.currentStep.value >= 2
                                ? Colors.pink.shade700
                                : Colors.grey.shade600,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        content: _buildAddMoreServices(controller),
                        isActive: controller.currentStep.value >= 2,
                        state: controller.currentStep.value > 2
                            ? StepState.complete
                            : StepState.indexed,
                      ),
                      // Paso 3: Seleccionar fecha
                      Step(
                        title: Text(
                          'Fecha',
                          style: TextStyle(
                            color: controller.currentStep.value >= 3
                                ? Colors.pink.shade700
                                : Colors.grey.shade600,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        content: _buildDateSelection(controller),
                        isActive: controller.currentStep.value >= 3,
                        state: controller.currentStep.value > 3
                            ? StepState.complete
                            : StepState.indexed,
                      ),
                      // Paso 4: Seleccionar horario
                      Step(
                        title: Text(
                          'Horario',
                          style: TextStyle(
                            color: controller.currentStep.value >= 4
                                ? Colors.pink.shade700
                                : Colors.grey.shade600,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        content: _buildTimeSelection(controller),
                        isActive: controller.currentStep.value >= 4,
                        state: controller.currentStep.value > 4
                            ? StepState.complete
                            : StepState.indexed,
                      ),
                      // Paso 5: Pago y términos
                      Step(
                        title: Text(
                          'Pago',
                          style: TextStyle(
                            color: controller.currentStep.value >= 5
                                ? Colors.pink.shade700
                                : Colors.grey.shade600,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        content: _buildPaymentAndTerms(controller),
                        isActive: controller.currentStep.value >= 5,
                        state: StepState.indexed,
                      ),
                    ],
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildServiceSelection(BookingController controller) {
    return Obx(() {
      if (controller.isLoading.value && controller.allServices.isEmpty) {
        return const Center(child: CircularProgressIndicator());
      }

      if (controller.error.value.isNotEmpty) {
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            controller.error.value,
            style: TextStyle(color: Colors.red.shade700),
          ),
        );
      }

      final availableServices = controller.availableServices;

      if (availableServices.isEmpty) {
        return const Center(
          child: Text('No hay más servicios disponibles para agregar'),
        );
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Selecciona un servicio',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade700,
            ),
          ),
          const SizedBox(height: 16),
          ...availableServices.map((service) {
            final isSelected =
                controller.currentService.value?.id == service.id;
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color:
                      isSelected ? Colors.pink.shade300 : Colors.grey.shade200,
                  width: isSelected ? 2 : 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: isSelected
                        ? Colors.pink.shade100
                        : Colors.grey.shade100,
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: RadioListTile<Service>(
                value: service,
                groupValue: controller.currentService.value,
                onChanged: (value) => controller.selectService(service),
                activeColor: Colors.pink.shade600,
                title: Text(
                  service.name,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: isSelected
                        ? Colors.pink.shade700
                        : Colors.grey.shade800,
                  ),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (service.description != null) ...[
                      const SizedBox(height: 4),
                      Text(service.description!),
                    ],
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(
                          '\$${service.price.toStringAsFixed(2)}',
                          style: TextStyle(
                            color: Colors.pink.shade600,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Text(
                          '${service.durationMin} min',
                          style: TextStyle(color: Colors.grey.shade600),
                        ),
                      ],
                    ),
                  ],
                ),
                secondary: Container(
                  width: 60,
                  height: 60,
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
                  child: service.imageUrl != null
                      ? ClipOval(
                          child: Image.network(
                            ApiConstants.getImageUrl(service.imageUrl),
                            width: 60,
                            height: 60,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Icon(Icons.spa,
                                  size: 30, color: Colors.white);
                            },
                          ),
                        )
                      : Icon(Icons.spa, size: 30, color: Colors.white),
                ),
              ),
            );
          }),
          if (controller.selectedPairs.isNotEmpty) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.pink.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.check_circle, color: Colors.pink.shade600),
                      const SizedBox(width: 8),
                      Text(
                        'Servicios seleccionados:',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: Colors.pink.shade700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ...controller.selectedPairs.map((pair) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(
                        '• ${pair.service.name} - ${pair.provider.name}',
                        style: TextStyle(color: Colors.pink.shade700),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ],
        ],
      );
    });
  }

  Widget _buildProviderSelection(BookingController controller) {
    return Obx(() {
      if (controller.isLoading.value && controller.availableProviders.isEmpty) {
        return const Center(child: CircularProgressIndicator());
      }

      if (controller.availableProviders.isEmpty) {
        return const Center(
          child: Text('No hay empleados disponibles para este servicio'),
        );
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Mostrar error de validación si existe
          if (controller.error.value.isNotEmpty &&
              controller.currentStep.value == 1) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.red.shade300, width: 1),
              ),
              child: Row(
                children: [
                  Icon(Icons.error_outline,
                      color: Colors.red.shade700, size: 24),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      controller.error.value,
                      style: TextStyle(
                        color: Colors.red.shade700,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (controller.currentService.value != null) ...[
            Container(
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: Colors.pink.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.pink.shade300),
              ),
              child: Row(
                children: [
                  Icon(Icons.spa, color: Colors.pink.shade600, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Servicio seleccionado: ${controller.currentService.value?.name ?? "No seleccionado"}',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Colors.pink.shade700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          Text(
            'Selecciona un empleado',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade700,
            ),
          ),
          const SizedBox(height: 16),
          ...controller.availableProviders.map((provider) {
            final isSelected =
                controller.currentProvider.value?.id == provider.id;
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color:
                      isSelected ? Colors.pink.shade300 : Colors.grey.shade200,
                  width: isSelected ? 2 : 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: isSelected
                        ? Colors.pink.shade100
                        : Colors.grey.shade100,
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ListTile(
                leading: Container(
                  width: 50,
                  height: 50,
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
                  child: Center(
                    child: Text(
                      provider.name[0].toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                      ),
                    ),
                  ),
                ),
                title: Text(
                  provider.name,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: isSelected ? Colors.pink.shade700 : null,
                  ),
                ),
                trailing: isSelected
                    ? Icon(Icons.check_circle, color: Colors.pink.shade600)
                    : null,
                onTap: () => controller.selectProvider(provider),
              ),
            );
          }),
        ],
      );
    });
  }

  Widget _buildDateSelection(BookingController controller) {
    return Obx(() {
      final selectedDate = controller.selectedDate.value;
      final now = DateTime.now();
      // Si es después de las 4 PM (16:00), fecha mínima es mañana
      // Si es antes de las 4 PM, fecha mínima es hoy
      final currentHour = now.hour;
      final minDate = currentHour >= 16
          ? DateTime(now.year, now.month, now.day + 1)
          : DateTime(now.year, now.month, now.day);
      // Fecha máxima: 2 años en el futuro para permitir navegación amplia
      final maxDate = DateTime(now.year + 2, 12, 31);

      return Builder(
        builder: (context) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Selecciona una fecha',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade700,
              ),
            ),
            const SizedBox(height: 16),
            if (selectedDate != null) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.pink.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.pink.shade300),
                ),
                child: Row(
                  children: [
                    Icon(Icons.calendar_today, color: Colors.pink.shade600),
                    const SizedBox(width: 12),
                    Text(
                      _formatDate(selectedDate),
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Colors.pink.shade700,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
            SizedBox(
              height: 350, // Aumentado para dar más espacio al calendario
              child: Theme(
                data: Theme.of(context).copyWith(
                  colorScheme: ColorScheme.light(
                    primary: const Color.fromARGB(153, 20, 137, 167),
                    onPrimary: Colors
                        .pink.shade400, // Texto blanco sobre el círculo rosa
                    surface: Colors.white,
                    onSurface: Colors
                        .black87, // Texto negro oscuro para días no seleccionados
                    secondary: Colors.pink.shade100,
                    onSecondary: Colors.pink.shade900,
                  ),
                ),
                child: CalendarDatePicker(
                  initialDate: selectedDate ?? minDate,
                  firstDate: minDate,
                  lastDate: maxDate,
                  onDateChanged: (date) {
                    // Validar fecha según la hora actual
                    final currentHour = now.hour;
                    final minAllowedDate = currentHour >= 16
                        ? DateTime(now.year, now.month, now.day + 1)
                        : DateTime(now.year, now.month, now.day);
                    final selected = DateTime(date.year, date.month, date.day);
                    if (selected.isBefore(minAllowedDate)) {
                      return; // No permitir fechas antes de la mínima permitida
                    }
                    controller.selectDate(date);
                  },
                ),
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildTimeSelection(BookingController controller) {
    return Obx(() {
      if (controller.isLoading.value && controller.availableSlots.isEmpty) {
        return const Center(child: CircularProgressIndicator());
      }

      if (controller.error.value.isNotEmpty) {
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            controller.error.value,
            style: TextStyle(color: Colors.red.shade700),
          ),
        );
      }

      if (controller.availableSlots.isEmpty) {
        return const Center(
          child: Text('No hay horarios disponibles para esta fecha'),
        );
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Selecciona un horario',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade700,
            ),
          ),
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              childAspectRatio: 2.5,
            ),
            itemCount: controller.availableSlots.length,
            itemBuilder: (context, index) {
              final slot = controller.availableSlots[index];
              final isSelected =
                  controller.selectedSlot.value?.startTime == slot.startTime;

              // Formatear solo la hora de inicio (ej: "9:00 AM")
              final startTimeParts = slot.startTime.split(':');
              final startHour = int.parse(startTimeParts[0]);
              final startMinute = int.parse(startTimeParts[1]);
              final startTime = TimeOfDay(hour: startHour, minute: startMinute);
              final startTimeStr = startTime.format(context);

              return InkWell(
                onTap:
                    slot.available ? () => controller.selectSlot(slot) : null,
                child: Container(
                  decoration: BoxDecoration(
                    color: isSelected
                        ? Colors.pink.shade600
                        : slot.available
                            ? Colors.grey.shade100
                            : Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isSelected
                          ? Colors.pink.shade600
                          : slot.available
                              ? Colors.grey.shade300
                              : Colors.grey.shade400,
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      startTimeStr,
                      style: TextStyle(
                        color: isSelected
                            ? Colors.white
                            : slot.available
                                ? Colors.grey.shade800
                                : Colors.grey.shade500,
                        fontWeight:
                            isSelected ? FontWeight.bold : FontWeight.normal,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          if (controller.selectedSlot.value != null) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.pink.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.access_time, color: Colors.pink.shade600),
                  const SizedBox(width: 12),
                  Text(
                    'Horario seleccionado: ${controller.selectedSlot.value != null ? _formatTime(controller.selectedSlot.value!.startTime) : "No seleccionado"}',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: Colors.pink.shade700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      );
    });
  }

  String _formatTime(String time) {
    final parts = time.split(':');
    final hour = int.parse(parts[0]);
    final minute = int.parse(parts[1]);
    final timeOfDay = TimeOfDay(hour: hour, minute: minute);
    return timeOfDay.format(Get.context!);
  }

  Widget _buildPaymentAndTerms(BookingController controller) {
    return Obx(() {
      return SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Resumen de la cita
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.pink.shade100,
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Resumen de la cita',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.pink.shade700,
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Servicios
                  ...controller.selectedPairs.map((pair) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                pair.service.name,
                                style: const TextStyle(fontSize: 14),
                              ),
                            ),
                            Text(
                              '\$${pair.service.price.toStringAsFixed(2)}',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.pink.shade700,
                              ),
                            ),
                          ],
                        ),
                      )),
                  const Divider(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Total',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '\$${controller.totalPrice.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.pink.shade700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Fecha y horario
                  if (controller.selectedDate.value != null) ...[
                    Builder(
                      builder: (context) {
                        final date = controller.selectedDate.value;
                        if (date == null) return const SizedBox.shrink();
                        return Row(
                          children: [
                            Icon(Icons.calendar_today,
                                size: 16, color: Colors.grey.shade600),
                            const SizedBox(width: 8),
                            Text(
                              _formatDate(date),
                              style: TextStyle(
                                  fontSize: 14, color: Colors.grey.shade700),
                            ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 8),
                  ],
                  if (controller.selectedSlot.value != null) ...[
                    Builder(
                      builder: (context) {
                        final slot = controller.selectedSlot.value;
                        if (slot == null) return const SizedBox.shrink();
                        return Row(
                          children: [
                            Icon(Icons.access_time,
                                size: 16, color: Colors.grey.shade600),
                            const SizedBox(width: 8),
                            Text(
                              _formatTime(slot.startTime),
                              style: TextStyle(
                                  fontSize: 14, color: Colors.grey.shade700),
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 24),
            // Formulario de tarjeta
            Text(
              'Datos de la tarjeta',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade700,
              ),
            ),
            const SizedBox(height: 16),
            // Selector de método de pago (siempre visible)
            Obx(() {
              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade300),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.shade200,
                      blurRadius: 5,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Método de pago',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey.shade800,
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<PaymentMethod>(
                      value: controller.selectedSavedMethod.value,
                      selectedItemBuilder: (BuildContext context) {
                        return [
                          // Item para "Agregar nueva tarjeta"
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.add_circle_outline,
                                color: Colors.pink.shade600,
                                size: 18,
                              ),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  'Agregar nueva tarjeta',
                                  style: TextStyle(
                                    color: Colors.pink.shade600,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          // Items para métodos guardados (versión corta para el display)
                          // No incluir ícono aquí porque ya está en prefixIcon
                          ...controller.savedPaymentMethods.map((method) {
                            return Text(
                              '${method.cardType} •••• ${method.last4}',
                              style: TextStyle(
                                color: Colors.black87,
                                fontSize: 14,
                              ),
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                            );
                          }),
                        ];
                      },
                      decoration: InputDecoration(
                        labelText: controller.savedPaymentMethods.isEmpty
                            ? 'Agregar nueva tarjeta'
                            : 'Seleccionar método de pago',
                        prefixIcon:
                            Icon(Icons.payment, color: Colors.pink.shade600),
                        filled: true,
                        fillColor: Colors.grey.shade50,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.grey.shade300),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide:
                              BorderSide(color: Colors.pink.shade600, width: 2),
                        ),
                      ),
                      items: [
                        DropdownMenuItem<PaymentMethod>(
                          value: null,
                          child: Text(
                            'Agregar nueva tarjeta',
                            style: TextStyle(
                              color: Colors.pink.shade600,
                              fontWeight: FontWeight.w600,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        ...controller.savedPaymentMethods.map((method) {
                          return DropdownMenuItem<PaymentMethod>(
                            value: method,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.credit_card,
                                  size: 18,
                                  color: Colors.pink.shade600,
                                ),
                                const SizedBox(width: 8),
                                Flexible(
                                  fit: FlexFit.loose,
                                  child: Text(
                                    '${method.cardType} •••• ${method.last4}${method.isDefault ? ' (Predeterminada)' : ''}',
                                    style: TextStyle(
                                      fontWeight: method.isDefault
                                          ? FontWeight.bold
                                          : FontWeight.normal,
                                      color: Colors.black87,
                                      fontSize: 14,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                    maxLines: 1,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ],
                      onChanged: (method) {
                        if (method == null) {
                          controller.clearSavedPaymentMethod();
                        } else {
                          controller.selectSavedPaymentMethod(method);
                        }
                      },
                    ),
                    // Mostrar preview de la tarjeta seleccionada
                    if (controller.selectedSavedMethod.value != null) ...[
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Colors.pink.shade600,
                              Colors.purple.shade600,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.pink.shade200,
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Icon(
                                  Icons.credit_card,
                                  color: Colors.white,
                                  size: 32,
                                ),
                                if (controller
                                        .selectedSavedMethod.value?.isDefault ??
                                    false)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.green.shade400,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      'Predeterminada',
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            Text(
                              '•••• •••• •••• ${controller.selectedSavedMethod.value?.last4 ?? ''}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 2,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'TITULAR',
                                        style: TextStyle(
                                          color: Colors.white70,
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        controller.selectedSavedMethod.value
                                                ?.cardHolderName ??
                                            '',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      'EXPIRA',
                                      style: TextStyle(
                                        color: Colors.white70,
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      controller.selectedSavedMethod.value
                                              ?.expiry ??
                                          '',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              );
            }),
            // Número de tarjeta (solo mostrar si no hay tarjeta guardada seleccionada)
            Obx(() {
              // Solo mostrar formulario si no hay tarjeta guardada seleccionada
              if (controller.selectedSavedMethod.value != null) {
                return const SizedBox.shrink();
              }

              final cardNumberValue = controller.cardNumber.value;
              final cardType = cardNumberValue.isNotEmpty
                  ? CardValidator.detectCardType(cardNumberValue)
                  : null;
              final isValid = cardNumberValue.isNotEmpty
                  ? CardValidator.isValidCardNumber(cardNumberValue)
                  : null;

              return TextFormField(
                controller: TextEditingController(text: cardNumberValue),
                decoration: InputDecoration(
                  labelText: 'Número de tarjeta',
                  hintText: '1234 5678 9012 3456',
                  prefixIcon:
                      Icon(Icons.credit_card, color: Colors.pink.shade600),
                  suffixIcon: cardType != null && cardType != 'Desconocida'
                      ? Padding(
                          padding: const EdgeInsets.all(12),
                          child: Text(
                            cardType,
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.grey.shade600,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        )
                      : null,
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide:
                        BorderSide(color: Colors.pink.shade600, width: 2),
                  ),
                  errorText: cardNumberValue.isNotEmpty && isValid == false
                      ? 'Número de tarjeta inválido'
                      : null,
                ),
                keyboardType: TextInputType.number,
                maxLength: 19,
                onChanged: (value) {
                  // Solo guardar números, sin espacios
                  final cleaned = value.replaceAll(RegExp(r'[^\d]'), '');
                  if (cleaned.length <= 19) {
                    controller.cardNumber.value = cleaned;
                  }
                },
              );
            }),
            // Nombre del titular (solo mostrar si no hay tarjeta guardada seleccionada)
            Obx(() {
              if (controller.selectedSavedMethod.value != null) {
                return const SizedBox.shrink();
              }

              final nameValue = controller.cardHolderName.value;
              final isValid = nameValue.isNotEmpty
                  ? CardValidator.isValidCardHolderName(nameValue)
                  : null;

              return Column(
                children: [
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: TextEditingController(text: nameValue),
                    decoration: InputDecoration(
                      labelText: 'Nombre del titular',
                      hintText: 'Juan Pérez',
                      prefixIcon:
                          Icon(Icons.person, color: Colors.pink.shade600),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide:
                            BorderSide(color: Colors.pink.shade600, width: 2),
                      ),
                      errorText: nameValue.isNotEmpty && isValid == false
                          ? 'Debe incluir nombre y apellido'
                          : null,
                    ),
                    textCapitalization: TextCapitalization.words,
                    onChanged: (value) =>
                        controller.cardHolderName.value = value,
                  ),
                ],
              );
            }),
            // Fecha de expiración y CVV (solo mostrar si no hay tarjeta guardada seleccionada)
            Obx(() {
              if (controller.selectedSavedMethod.value != null) {
                // Si hay tarjeta guardada, solo mostrar CVV
                final cvvValue = controller.cardCvv.value;
                final cardType =
                    'Visa'; // Asumir Visa como tipo por defecto para CVV
                final isValid = cvvValue.isNotEmpty
                    ? CardValidator.isValidCVV(cvvValue, cardType)
                    : null;
                final maxLength = 3;

                return Column(
                  children: [
                    const SizedBox(height: 16),
                    TextFormField(
                      decoration: InputDecoration(
                        labelText: 'CVV',
                        hintText: '123',
                        prefixIcon:
                            Icon(Icons.lock, color: Colors.pink.shade600),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.grey.shade300),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide:
                              BorderSide(color: Colors.pink.shade600, width: 2),
                        ),
                        errorText: cvvValue.isNotEmpty && isValid == false
                            ? 'CVV inválido'
                            : null,
                        helperText: 'Ingresa el CVV de tu tarjeta guardada',
                        helperStyle: TextStyle(
                            color: Colors.grey.shade600, fontSize: 12),
                      ),
                      keyboardType: TextInputType.number,
                      maxLength: maxLength,
                      obscureText: true,
                      onChanged: (value) {
                        final cleaned = value.replaceAll(RegExp(r'[^\d]'), '');
                        if (cleaned.length <= maxLength) {
                          controller.cardCvv.value = cleaned;
                        }
                      },
                    ),
                  ],
                );
              }

              // Si no hay tarjeta guardada, mostrar fecha de expiración y CVV
              return Column(
                children: [
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Obx(() {
                          final expiryValue = controller.cardExpiry.value;
                          final isValid = expiryValue.isNotEmpty
                              ? CardValidator.isValidExpiryDate(expiryValue)
                              : null;

                          return TextFormField(
                            controller:
                                TextEditingController(text: expiryValue),
                            decoration: InputDecoration(
                              labelText: 'MM/AA',
                              hintText: 'MM/AA',
                              prefixIcon: Icon(Icons.calendar_today,
                                  color: Colors.pink.shade600),
                              filled: true,
                              fillColor: Colors.white,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide:
                                    BorderSide(color: Colors.grey.shade300),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(
                                    color: Colors.pink.shade600, width: 2),
                              ),
                              errorText:
                                  expiryValue.isNotEmpty && isValid == false
                                      ? 'Fecha inválida'
                                      : null,
                            ),
                            keyboardType: TextInputType.number,
                            maxLength: 5,
                            inputFormatters: [
                              _ExpiryDateFormatter(),
                            ],
                            onChanged: (value) {
                              controller.cardExpiry.value = value;
                            },
                          );
                        }),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Obx(() {
                          final cvvValue = controller.cardCvv.value;
                          final cardType =
                              controller.cardNumber.value.isNotEmpty
                                  ? CardValidator.detectCardType(
                                      controller.cardNumber.value)
                                  : null;
                          final isValid = cvvValue.isNotEmpty
                              ? CardValidator.isValidCVV(cvvValue, cardType)
                              : null;
                          final maxLength =
                              cardType == 'American Express' ? 4 : 3;

                          return TextFormField(
                            decoration: InputDecoration(
                              labelText: 'CVV',
                              hintText: maxLength == 4 ? '1234' : '123',
                              prefixIcon:
                                  Icon(Icons.lock, color: Colors.pink.shade600),
                              filled: true,
                              fillColor: Colors.white,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide:
                                    BorderSide(color: Colors.grey.shade300),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(
                                    color: Colors.pink.shade600, width: 2),
                              ),
                              errorText: cvvValue.isNotEmpty && isValid == false
                                  ? 'CVV inválido'
                                  : null,
                            ),
                            keyboardType: TextInputType.number,
                            maxLength: maxLength,
                            obscureText: true,
                            onChanged: (value) {
                              final cleaned =
                                  value.replaceAll(RegExp(r'[^\d]'), '');
                              if (cleaned.length <= maxLength) {
                                controller.cardCvv.value = cleaned;
                              }
                            },
                          );
                        }),
                      ),
                    ],
                  ),
                ],
              );
            }),
            const SizedBox(height: 24),
            // Términos y condiciones
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.blue.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Términos y Condiciones',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue.shade900,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '• 48 horas antes de tu cita debes confirmar. Si no confirmas, la cita se cancelará automáticamente.\n\n'
                    '• Si confirmas y cancelas entre 48 y 24 horas antes de la cita, se te descontará el 50% del costo total de todos los servicios agendados.\n\n'
                    '• Si llegas el día de la cita y no te presentas, se te cobrará el 100% del costo total de los servicios agendados, a pesar de que no asististe.',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.blue.shade800,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            // Checkbox de aceptación
            Row(
              children: [
                Obx(() => Checkbox(
                      value: controller.termsAccepted.value,
                      onChanged: (value) =>
                          controller.termsAccepted.value = value ?? false,
                      activeColor: Colors.pink.shade600,
                    )),
                Expanded(
                  child: GestureDetector(
                    onTap: () => controller.termsAccepted.value =
                        !controller.termsAccepted.value,
                    child: Text(
                      'Acepto los términos y condiciones',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    });
  }

  Widget _buildAddMoreServices(BookingController controller) {
    return Obx(() {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Mostrar servicios ya seleccionados
          if (controller.selectedPairs.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.pink.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.pink.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.check_circle, color: Colors.pink.shade600),
                      const SizedBox(width: 8),
                      Text(
                        'Servicios seleccionados:',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.pink.shade700,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ...controller.selectedPairs.asMap().entries.map((entry) {
                    final index = entry.key;
                    final pair = entry.value;
                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  pair.service.name,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: Colors.pink.shade700,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Empleado: ${pair.provider.name}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: Icon(Icons.delete_outline,
                                color: Colors.red.shade400),
                            onPressed: () =>
                                controller.removeServiceProviderPair(index),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],
          Text(
            '¿Deseas agregar otro servicio?',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade800,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    controller.wantsToAddMore.value = true;
                    controller.nextStep();
                  },
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    side: BorderSide(color: Colors.pink.shade300, width: 2),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Text(
                    'Sí, agregar otro',
                    style: TextStyle(
                      color: Colors.pink.shade600,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  height: 56,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Colors.pink.shade400,
                        Colors.purple.shade400,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: ElevatedButton(
                    onPressed: () {
                      controller.wantsToAddMore.value = false;
                      controller.nextStep();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: const Text(
                      'No, continuar',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      );
    });
  }
}

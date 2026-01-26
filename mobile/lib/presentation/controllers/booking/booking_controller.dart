import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/repositories/service_repository.dart';
import '../../../data/repositories/availability_repository.dart';
import '../../../data/repositories/appointment_repository.dart';
import '../../../data/repositories/payment_repository.dart';
import '../../../data/repositories/payment_method_repository.dart';
import '../../../data/models/service/service.dart';
import '../../../data/models/user/user.dart';
import '../../../data/models/payment_method/payment_method.dart';
import '../../../app/routes/app_routes.dart';
import '../../../core/services/error_handler.dart';
import '../../../core/utils/card_validator.dart';

// Modelo para pares servicio-empleado
class ServiceProviderPair {
  final Service service;
  final User provider;

  ServiceProviderPair({
    required this.service,
    required this.provider,
  });
}

class BookingController extends GetxController {
  final ServiceRepository _serviceRepository = Get.find();
  final AvailabilityRepository _availabilityRepository = Get.find();
  final AppointmentRepository _appointmentRepository = Get.find();
  final PaymentRepository _paymentRepository = Get.find();
  final PaymentMethodRepository _paymentMethodRepository = Get.find();

  // Métodos de pago guardados
  final RxList<PaymentMethod> savedPaymentMethods = <PaymentMethod>[].obs;
  final Rx<PaymentMethod?> selectedSavedMethod = Rx<PaymentMethod?>(null);

  // Estado del flujo
  final RxInt currentStep = 0.obs;
  final RxBool isLoading = false.obs;
  final RxString error = ''.obs;

  // Servicios disponibles
  final RxList<Service> allServices = <Service>[].obs;
  final RxMap<String, bool?> servicesWithProviders = <String, bool?>{}.obs;
  
  // Pares servicio-empleado seleccionados
  final RxList<ServiceProviderPair> selectedPairs = <ServiceProviderPair>[].obs;
  
  // Selección actual (temporal)
  final Rx<Service?> currentService = Rx<Service?>(null);
  final RxList<User> availableProviders = <User>[].obs;
  final Rx<User?> currentProvider = Rx<User?>(null);
  
  // Paso final: Fecha y horario
  final Rx<DateTime?> selectedDate = Rx<DateTime?>(null);
  final RxList<AvailabilitySlot> availableSlots = <AvailabilitySlot>[].obs;
  final Rx<AvailabilitySlot?> selectedSlot = Rx<AvailabilitySlot?>(null);
  
  // Paso de pago: Datos de tarjeta y términos
  final RxString cardNumber = ''.obs;
  final RxString cardHolderName = ''.obs;
  final RxString cardExpiry = ''.obs; // MM/YY
  final RxString cardCvv = ''.obs;
  final RxBool termsAccepted = false.obs;
  
  // Control de flujo
  final RxBool wantsToAddMore = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadServices();
  }

  Future<void> loadServices() async {
    try {
      isLoading.value = true;
      error.value = '';
      
      print('=== INICIO: Cargando servicios ===');
      
      // El backend ya filtra por business_id y solo retorna servicios activos
      final services = await _serviceRepository.getServices();
      print('Total servicios recibidos del backend: ${services.length}');
      
      final activeServices = services.where((s) => s.isActive).toList();
      print('Servicios activos después del filtro: ${activeServices.length}');
      
      if (activeServices.isEmpty) {
        print('⚠️ No hay servicios activos disponibles');
        allServices.value = [];
        return;
      }
      
      // Verificar qué servicios tienen empleados asignados
      // Intentar múltiples fechas para asegurar que encontramos empleados asignados
      final checkDates = [
        DateTime.now(),
        DateTime.now().add(const Duration(days: 1)),
        DateTime.now().add(const Duration(days: 7)),
      ];
      
      final servicesWithEmployees = <Service>[];
      final servicesChecked = <String>{};
      
      for (var service in activeServices) {
        // Evitar verificar el mismo servicio múltiples veces
        if (servicesChecked.contains(service.id)) {
          continue;
        }
        servicesChecked.add(service.id);
        
        bool hasEmployees = false;
        
        // Intentar verificar con múltiples fechas
        for (var checkDate in checkDates) {
          try {
            final dateStr = '${checkDate.year}-${checkDate.month.toString().padLeft(2, '0')}-${checkDate.day.toString().padLeft(2, '0')}';
            
            print('Verificando servicio "${service.name}" (${service.id}) para fecha $dateStr');
            
            // Llamar al endpoint de availability para verificar si hay empleados asignados
            final availability = await _availabilityRepository.getAvailability(
              date: dateStr,
              serviceId: service.id,
            );
            
            // Extraer empleados únicos de los slots
            // Si hay slots (aunque no estén disponibles o sean placeholders), significa que hay empleados asignados
            final providerIds = availability.slots
                .map((slot) => slot.providerUserId)
                .toSet();
            
            print('  → Servicio "${service.name}": ${providerIds.length} empleado(s) encontrado(s) para fecha $dateStr (${availability.slots.length} slots totales)');
            
            // Si hay al menos un empleado asignado (incluso si no tiene horarios configurados),
            // marcar como válido. Los slots pueden ser placeholders con available=false
            if (providerIds.isNotEmpty) {
              hasEmployees = true;
              print('  ✅ Servicio "${service.name}" tiene empleados asignados');
              break; // No necesitamos verificar más fechas
            }
          } catch (e) {
            print('  ⚠️ Error verificando servicio "${service.name}" para fecha ${checkDate.toString()}: $e');
            // Continuar con la siguiente fecha
            continue;
          }
        }
        
        if (hasEmployees) {
          servicesWithEmployees.add(service);
          servicesWithProviders[service.id] = true;
        } else {
          servicesWithProviders[service.id] = false;
          print('❌ Servicio "${service.name}" NO tiene empleados asignados - EXCLUIDO');
        }
      }
      
      allServices.value = servicesWithEmployees;
      print('=== RESULTADO FINAL ===');
      print('Total servicios con empleados asignados: ${servicesWithEmployees.length} de ${activeServices.length}');
      print('Servicios incluidos: ${servicesWithEmployees.map((s) => s.name).join(", ")}');
      
      if (servicesWithEmployees.isEmpty) {
        error.value = 'No hay servicios disponibles con empleados asignados';
      }
    } catch (e) {
      error.value = ErrorHandler.getErrorMessage(e);
      print('❌ Error general al cargar servicios: $e');
      print('Stack trace: ${StackTrace.current}');
    } finally {
      isLoading.value = false;
      print('=== FIN: Carga de servicios completada ===');
    }
  }

  // Obtener servicios disponibles (excluyendo los ya seleccionados)
  // Solo servicios que tienen empleados asignados (ya filtrado en loadServices)
  List<Service> get availableServices {
    final selectedServiceIds = selectedPairs.map((p) => p.service.id).toList();
    return allServices.where((s) => 
      !selectedServiceIds.contains(s.id) &&
      (servicesWithProviders[s.id] ?? false)
    ).toList();
  }

  void selectService(Service service) {
    currentService.value = service;
    currentProvider.value = null;
    availableProviders.clear();
    // Verificar si el servicio tiene empleados antes de cargar
    loadProvidersForService(service).then((_) {
      // Si hay empleados disponibles, avanzar automáticamente al siguiente paso
      if (availableProviders.isNotEmpty) {
        // Pequeño delay para que la UI se actualice
        Future.delayed(const Duration(milliseconds: 300), () {
          currentStep.value = 1;
        });
      }
    });
  }

  bool isServiceSelected(Service service) {
    return selectedPairs.any((p) => p.service.id == service.id);
  }

  Future<void> loadProvidersForService(Service service) async {
    try {
      isLoading.value = true;
      error.value = '';

      // Usar la fecha de hoy para obtener disponibilidad
      final today = DateTime.now();
      final dateStr = '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';

      final availability = await _availabilityRepository.getAvailability(
        date: dateStr,
        serviceId: service.id,
      );

      // Extraer empleados únicos de los slots (incluyendo placeholders)
      // Mostrar todos los empleados asignados, incluso si no tienen horarios configurados
      final providerMap = <String, String>{};
      for (var slot in availability.slots) {
        // Incluir todos los empleados, disponibles o no (para mostrar los que no tienen horarios)
        if (!providerMap.containsKey(slot.providerUserId)) {
          providerMap[slot.providerUserId] = slot.providerName;
        }
      }
      
      print('Empleados encontrados para servicio ${service.name}: ${providerMap.length}');
      print('Empleados: ${providerMap.values.join(", ")}');

      // Convertir a lista de User
      availableProviders.value = providerMap.entries.map((entry) {
        return User(
          id: entry.key,
          businessId: '',
          name: entry.value,
          isActive: true,
        );
      }).toList();

      if (availableProviders.isEmpty) {
        error.value = 'No hay empleados disponibles para este servicio';
      }
    } catch (e) {
      error.value = ErrorHandler.getErrorMessage(e);
    } finally {
      isLoading.value = false;
    }
  }

  void selectProvider(User provider) {
    currentProvider.value = provider;
    // Limpiar el error cuando se selecciona un empleado
    if (error.value.isNotEmpty && error.value.contains('empleado')) {
      error.value = '';
    }
  }

  void addServiceProviderPair() {
    if (currentService.value == null || currentProvider.value == null) {
      error.value = 'Selecciona un servicio y un empleado';
      return;
    }

    selectedPairs.add(ServiceProviderPair(
      service: currentService.value!,
      provider: currentProvider.value!,
    ));

    // Limpiar selección actual
    currentService.value = null;
    currentProvider.value = null;
    availableProviders.clear();
  }

  void removeServiceProviderPair(int index) {
    if (index >= 0 && index < selectedPairs.length) {
      selectedPairs.removeAt(index);
    }
  }

  void selectDate(DateTime date) {
    selectedDate.value = date;
    loadAvailableSlots();
  }

  Future<void> loadAvailableSlots() async {
    if (selectedPairs.isEmpty || selectedDate.value == null) {
      return;
    }

    try {
      isLoading.value = true;
      error.value = '';

      // Usar el primer par servicio-empleado para obtener horarios
      // En el futuro se puede mejorar para mostrar horarios que funcionen para todos los servicios
      final firstPair = selectedPairs.first;
      final date = selectedDate.value!;
      final dateStr = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

      final availability = await _availabilityRepository.getAvailability(
        date: dateStr,
        serviceId: firstPair.service.id,
        providerUserId: firstPair.provider.id,
      );

      // Filtrar solo slots disponibles y que empiecen en hora en punto (:00)
      // También agrupar por hora de inicio para mostrar solo un slot por hora
      final filteredSlots = availability.slots
          .where((slot) {
            // Solo slots disponibles
            if (!slot.available) return false;
            
            // Verificar que el minuto de inicio sea :00 (hora en punto)
            final timeParts = slot.startTime.split(':');
            if (timeParts.length < 2) return false;
            final minute = int.tryParse(timeParts[1]) ?? -1;
            return minute == 0;
          })
          .toList();
      
      // Agrupar por hora de inicio para evitar duplicados
      final uniqueSlots = <String, AvailabilitySlot>{};
      for (final slot in filteredSlots) {
        final hour = slot.startTime.split(':')[0];
        if (!uniqueSlots.containsKey(hour)) {
          uniqueSlots[hour] = slot;
        }
      }
      
      availableSlots.value = uniqueSlots.values.toList()..sort((a, b) {
        return a.startTime.compareTo(b.startTime);
      });

      if (availableSlots.isEmpty) {
        error.value = 'No hay horarios disponibles para esta fecha';
      }
    } catch (e) {
      error.value = ErrorHandler.getErrorMessage(e);
    } finally {
      isLoading.value = false;
    }
  }

  void selectSlot(AvailabilitySlot slot) {
    selectedSlot.value = slot;
  }

  Future<void> confirmBooking() async {
    // Prevenir doble submit
    if (isLoading.value) {
      print('⚠️ [BookingController] confirmBooking already in progress, ignoring duplicate call');
      return;
    }
    
    if (selectedPairs.isEmpty ||
        selectedDate.value == null ||
        selectedSlot.value == null) {
      error.value = 'Completa todos los pasos';
      return;
    }

    try {
      isLoading.value = true;
      error.value = '';
      
      print('📅 [BookingController] Creating appointment - Date: ${selectedDate.value}, Time: ${selectedSlot.value?.startTime}, Provider: ${selectedPairs.first.provider.id}');

      final date = selectedDate.value!;
      final dateStr = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

      // Usar el empleado del primer servicio para crear la cita
      // Nota: El backend actualmente solo acepta un provider_user_id
      // Si necesitas múltiples empleados, necesitarías crear múltiples citas o modificar el backend
      final firstPair = selectedPairs.first;

      await _appointmentRepository.createAppointment(
        staffId: firstPair.provider.id,
        date: dateStr,
        startTime: selectedSlot.value!.startTime,
        serviceIds: selectedPairs.map((p) => p.service.id).toList(),
      );

      // Detener loading antes de navegar
      isLoading.value = false;
      
      // Limpiar y volver a home
      reset();
      Get.offAllNamed(AppRoutes.home);
      Get.snackbar(
        'Éxito',
        'Cita agendada correctamente',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      String errorMsg = ErrorHandler.getErrorMessage(e);
      
      // Si el error es que el horario ya está ocupado, recargar los horarios disponibles
      final lowerError = errorMsg.toLowerCase();
      if (lowerError.contains('horario') || 
          lowerError.contains('disponible') ||
          lowerError.contains('ocupado')) {
        // Recargar los horarios disponibles para actualizar la lista
        await loadAvailableSlots();
        
        // Mostrar snackbar más visible para este error específico
        Get.snackbar(
          'Horario no disponible',
          'Este horario ya está ocupado. Los horarios disponibles se han actualizado. Por favor, selecciona otro horario.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.orange.shade100,
          colorText: Colors.orange.shade900,
          icon: Icon(Icons.warning, color: Colors.orange.shade700),
          duration: const Duration(seconds: 4),
          margin: const EdgeInsets.all(16),
        );
      }
      
      error.value = errorMsg;
      isLoading.value = false;
    }
  }

  Future<void> nextStep() async {
    if (currentStep.value == 0) {
      // Paso 0: Seleccionar servicio
      if (currentService.value == null) {
        error.value = 'Selecciona un servicio';
        return;
      }
      currentStep.value = 1;
    } else if (currentStep.value == 1) {
      // Paso 1: Seleccionar empleado
      if (currentProvider.value == null) {
        error.value = 'Selecciona un empleado';
        return;
      }
      // Agregar el par servicio-empleado
      addServiceProviderPair();
      // Preguntar si quiere agregar más servicios
      currentStep.value = 2;
    } else if (currentStep.value == 2) {
      // Paso 2: ¿Agregar más servicios?
      if (wantsToAddMore.value) {
        // Volver a seleccionar servicio
        currentStep.value = 0;
        wantsToAddMore.value = false;
      } else {
        // Continuar a fecha
        currentStep.value = 3;
      }
    } else if (currentStep.value == 3) {
      // Paso 3: Seleccionar fecha
      if (selectedDate.value == null) {
        error.value = 'Selecciona una fecha';
        return;
      }
      currentStep.value = 4;
    } else if (currentStep.value == 4) {
      // Paso 4: Seleccionar horario
      if (selectedSlot.value == null) {
        error.value = 'Selecciona un horario';
        return;
      }
      // Cargar métodos de pago guardados antes de avanzar al paso de pago
      await loadSavedPaymentMethods();
      currentStep.value = 5;
    } else if (currentStep.value == 5) {
      // Paso 5: Pago y términos
      // Validar términos y condiciones primero
      if (!termsAccepted.value) {
        error.value = 'Debes aceptar los términos y condiciones';
        return;
      }
      
      // Si hay una tarjeta guardada seleccionada, solo validar CVV
      if (selectedSavedMethod.value != null) {
        if (cardCvv.value.isEmpty) {
          error.value = 'Ingresa el CVV de tu tarjeta';
          return;
        }
        // Validar formato de CVV
        if (!CardValidator.isValidCVV(cardCvv.value, null)) {
          error.value = 'CVV inválido';
          return;
        }
        // Si todo está bien, proceder con la validación del backend
        validateCardWithBackend();
        return;
      }
      
      // Para tarjetas nuevas, validar todos los campos usando el validador
      final validationErrors = CardValidator.validateCard(
        cardNumber: cardNumber.value,
        cardHolderName: cardHolderName.value,
        expiry: cardExpiry.value,
        cvv: cardCvv.value,
      );
      
      if (validationErrors.isNotEmpty) {
        // Mostrar el primer error encontrado
        error.value = validationErrors.values.first ?? 'Error en los datos de la tarjeta';
        return;
      }
      
      // Si todas las validaciones locales pasan, validar con el backend
      validateCardWithBackend();
    }
    error.value = '';
  }

  /// Valida la tarjeta con el backend antes de confirmar la cita
  Future<void> validateCardWithBackend() async {
    try {
      isLoading.value = true;
      error.value = '';

      // Si es una tarjeta guardada, siempre usar los datos de la tarjeta seleccionada
      if (selectedSavedMethod.value != null) {
        final savedMethod = selectedSavedMethod.value!;
        
        // Para tarjetas guardadas, validamos que el CVV esté ingresado
        if (cardCvv.value.isEmpty) {
          error.value = 'Ingresa el CVV de tu tarjeta';
          isLoading.value = false;
          return;
        }
        
        // Validar formato de CVV
        if (!CardValidator.isValidCVV(cardCvv.value, savedMethod.cardType)) {
          error.value = 'CVV inválido';
          isLoading.value = false;
          return;
        }
        
        // Usar siempre los datos de la tarjeta guardada seleccionada
        // Nota: No podemos validar con el backend el número completo porque no lo tenemos
        // La tarjeta ya está guardada y validada, solo necesitamos el CVV
        // Proceder directamente con la confirmación usando la tarjeta guardada
        await confirmBooking();
        return;
      }

      // Para tarjetas nuevas, validar con el backend
      await _paymentRepository.validateCard(
        cardNumber: cardNumber.value,
        cardHolderName: cardHolderName.value,
        expiry: cardExpiry.value,
        cvv: cardCvv.value,
      );

      // Guardar la tarjeta como método de pago
      try {
        await _paymentMethodRepository.create(
          cardNumber: cardNumber.value,
          cardHolderName: cardHolderName.value,
          expiry: cardExpiry.value,
          cvv: cardCvv.value,
          isDefault: true, // Si es la primera, será default
        );
      } catch (e) {
        // Si falla al guardar, no es crítico, continuar con la cita
        print('No se pudo guardar el método de pago: $e');
      }

      // Si la validación pasa, proceder con la confirmación de la cita
      await confirmBooking();
    } catch (e) {
      error.value = ErrorHandler.getErrorMessage(e);
      isLoading.value = false;
    }
  }

  void previousStep() {
    if (currentStep.value > 0) {
      currentStep.value--;
      error.value = '';
    }
  }

  void reset() {
    currentStep.value = 0;
    selectedPairs.clear();
    currentService.value = null;
    currentProvider.value = null;
    availableProviders.clear();
    selectedDate.value = null;
    availableSlots.clear();
    selectedSlot.value = null;
    wantsToAddMore.value = false;
    cardNumber.value = '';
    cardHolderName.value = '';
    cardExpiry.value = '';
    cardCvv.value = '';
    termsAccepted.value = false;
    savedPaymentMethods.clear();
    selectedSavedMethod.value = null;
    error.value = '';
  }

  // Cargar métodos de pago guardados cuando se llega al paso de pago
  Future<void> loadSavedPaymentMethods() async {
    try {
      final methods = await _paymentMethodRepository.getAll();
      savedPaymentMethods.value = methods;
      
      // Preseleccionar el método por defecto si existe, pero el cliente puede cambiar la selección
      // La tarjeta que el cliente seleccione explícitamente será la que se use para cargar los gastos
      if (selectedSavedMethod.value == null) {
        final defaultMethod = methods.firstWhereOrNull((m) => m.isDefault);
        if (defaultMethod != null) {
          selectSavedPaymentMethod(defaultMethod);
        }
      }
      // Si ya hay una tarjeta seleccionada, mantener esa selección (respeta la elección del cliente)
    } catch (e) {
      // Si falla, continuar sin métodos guardados
      print('Error al cargar métodos de pago: $e');
    }
  }

  // Seleccionar un método de pago guardado y autocompletar campos
  void selectSavedPaymentMethod(PaymentMethod method) {
    selectedSavedMethod.value = method;
    // No podemos autocompletar el número completo ni CVV por seguridad
    // Solo mostramos los últimos 4 dígitos y el nombre
    cardNumber.value = '**** **** **** ${method.last4}';
    cardHolderName.value = method.cardHolderName;
    cardExpiry.value = method.expiry;
    // CVV debe ingresarse manualmente por seguridad
    cardCvv.value = '';
  }

  // Limpiar selección de método guardado
  void clearSavedPaymentMethod() {
    selectedSavedMethod.value = null;
    cardNumber.value = '';
    cardHolderName.value = '';
    cardExpiry.value = '';
    cardCvv.value = '';
  }
  
  // Calcular costo total
  double get totalPrice {
    return selectedPairs.fold(0.0, (sum, pair) => sum + pair.service.price);
  }
}



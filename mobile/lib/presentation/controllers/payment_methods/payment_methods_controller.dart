import 'package:get/get.dart';
import '../../../data/repositories/payment_method_repository.dart';
import '../../../data/models/payment_method/payment_method.dart';
import '../../../core/utils/card_validator.dart';
import '../../../core/services/error_handler.dart';

class PaymentMethodsController extends GetxController {
  final PaymentMethodRepository _repository = Get.find();

  final RxList<PaymentMethod> paymentMethods = <PaymentMethod>[].obs;
  final Rx<PaymentMethod?> defaultMethod = Rx<PaymentMethod?>(null);
  final RxBool isLoading = false.obs;
  final RxString error = ''.obs;

  // Campos para agregar/editar método de pago
  final RxString cardNumber = ''.obs;
  final RxString cardHolderName = ''.obs;
  final RxString cardExpiry = ''.obs;
  final RxString cardCvv = ''.obs;
  final RxBool isDefault = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadPaymentMethods();
  }

  Future<void> loadPaymentMethods() async {
    try {
      isLoading.value = true;
      error.value = '';

      final methods = await _repository.getAll();
      paymentMethods.value = methods;

      // Buscar el método por defecto
      final defaultMethodFound = methods.firstWhereOrNull((m) => m.isDefault);
      defaultMethod.value = defaultMethodFound;
    } catch (e) {
      error.value = ErrorHandler.getErrorMessage(e);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> addPaymentMethod() async {
    try {
      isLoading.value = true;
      error.value = '';

      // Validar campos
      final validationErrors = CardValidator.validateCard(
        cardNumber: cardNumber.value,
        cardHolderName: cardHolderName.value,
        expiry: cardExpiry.value,
        cvv: cardCvv.value,
      );

      if (validationErrors.isNotEmpty) {
        error.value = validationErrors.values.first ?? 'Error en los datos de la tarjeta';
        isLoading.value = false;
        return;
      }

      // Crear método de pago
      await _repository.create(
        cardNumber: cardNumber.value,
        cardHolderName: cardHolderName.value,
        expiry: cardExpiry.value,
        cvv: cardCvv.value,
        isDefault: isDefault.value,
      );

      // Recargar lista
      await loadPaymentMethods();

      // Limpiar campos
      resetForm();

      Get.back(); // Cerrar modal/dialog
      Get.snackbar('Éxito', 'Método de pago agregado correctamente');
    } catch (e) {
      error.value = ErrorHandler.getErrorMessage(e);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updatePaymentMethod(String id) async {
    try {
      isLoading.value = true;
      error.value = '';

      await _repository.update(
        id: id,
        expiry: cardExpiry.value.isNotEmpty ? cardExpiry.value : null,
        cardHolderName: cardHolderName.value.isNotEmpty ? cardHolderName.value : null,
        isDefault: isDefault.value,
      );

      await loadPaymentMethods();
      resetForm();
      Get.back();
      Get.snackbar('Éxito', 'Método de pago actualizado correctamente');
    } catch (e) {
      error.value = ErrorHandler.getErrorMessage(e);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deletePaymentMethod(String id) async {
    try {
      isLoading.value = true;
      error.value = '';

      await _repository.delete(id);
      await loadPaymentMethods();

      Get.snackbar('Éxito', 'Método de pago eliminado correctamente');
    } catch (e) {
      error.value = ErrorHandler.getErrorMessage(e);
      Get.snackbar('Error', error.value);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> setAsDefault(String id) async {
    try {
      isLoading.value = true;
      error.value = '';

      await _repository.update(id: id, isDefault: true);
      await loadPaymentMethods();

      Get.snackbar('Éxito', 'Método de pago establecido como predeterminado');
    } catch (e) {
      error.value = ErrorHandler.getErrorMessage(e);
      Get.snackbar('Error', error.value);
    } finally {
      isLoading.value = false;
    }
  }

  void resetForm() {
    cardNumber.value = '';
    cardHolderName.value = '';
    cardExpiry.value = '';
    cardCvv.value = '';
    isDefault.value = false;
    error.value = '';
  }

  void loadMethodForEdit(PaymentMethod method) {
    // No cargamos el número completo ni CVV por seguridad
    cardHolderName.value = method.cardHolderName;
    cardExpiry.value = method.expiry;
    isDefault.value = method.isDefault;
  }
}


import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../controllers/payment_methods/payment_methods_controller.dart';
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

      // Si tiene 1 dígito, solo mostrar el dígito
      if (text.length == 1) {
        final digit = int.tryParse(text) ?? 0;
        // Si es mayor a 1, no permitir (meses válidos: 01-12)
        if (digit > 1) {
          return oldValue;
        }
        return TextEditingValue(
          text: text,
          selection: TextSelection.collapsed(offset: text.length),
        );
      }

      // Si tiene 2 dígitos, validar mes
      if (text.length == 2) {
        final monthInt = int.tryParse(text) ?? 0;
        // Validar que el mes sea válido (01-12)
        if (monthInt > 12 || monthInt < 1) {
          return oldValue; // No permitir meses inválidos
        }
        return TextEditingValue(
          text: text,
          selection: TextSelection.collapsed(offset: text.length),
        );
      }

      // Si tiene 3 o más dígitos, formatear como MM/AA
      final month = text.substring(0, 2);
      final monthInt = int.tryParse(month) ?? 0;

      // Validar mes (01-12)
      if (monthInt > 12 || monthInt < 1) {
        return oldValue; // No permitir meses inválidos
      }

      // Extraer año (máximo 2 dígitos)
      final year = text.length > 2
          ? text.substring(2, text.length > 4 ? 4 : text.length)
          : '';

      // Formatear como MM/AA
      final formatted = '$month/$year';

      // Calcular posición del cursor
      int cursorPosition = formatted.length;

      return TextEditingValue(
        text: formatted,
        selection: TextSelection.collapsed(offset: cursorPosition),
      );
    } catch (e) {
      // Si hay algún error, retornar el valor anterior
      return oldValue;
    }
  }
}

class PaymentMethodsView extends StatelessWidget {
  const PaymentMethodsView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(PaymentMethodsController());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Métodos de Pago'),
        backgroundColor: Colors.pink.shade600,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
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
        child: Obx(() {
          if (controller.isLoading.value && controller.paymentMethods.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          return Column(
            children: [
              // Lista de métodos de pago
              Expanded(
                child: controller.paymentMethods.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.credit_card_off,
                              size: 64,
                              color: Colors.grey.shade400,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No tienes métodos de pago guardados',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: controller.paymentMethods.length,
                        itemBuilder: (context, index) {
                          final method = controller.paymentMethods[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            elevation: 2,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: ListTile(
                              leading: Container(
                                width: 50,
                                height: 50,
                                decoration: BoxDecoration(
                                  color: Colors.pink.shade100,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Icon(
                                  Icons.credit_card,
                                  color: Colors.pink.shade600,
                                ),
                              ),
                              title: Text(
                                '${method.cardType} •••• ${method.last4}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(method.cardHolderName),
                                  Text('Expira: ${method.expiry}'),
                                  if (method.isDefault)
                                    Container(
                                      margin: const EdgeInsets.only(top: 4),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.green.shade100,
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        'Predeterminada',
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: Colors.green.shade700,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              trailing: PopupMenuButton(
                                itemBuilder: (context) => [
                                  if (!method.isDefault)
                                    PopupMenuItem(
                                      child: const Text(
                                          'Establecer como predeterminada'),
                                      onTap: () =>
                                          controller.setAsDefault(method.id),
                                    ),
                                  PopupMenuItem(
                                    child: const Text('Eliminar'),
                                    onTap: () {
                                      Get.dialog(
                                        AlertDialog(
                                          title: const Text(
                                              'Eliminar método de pago'),
                                          content: const Text(
                                            '¿Estás seguro de que deseas eliminar este método de pago?',
                                          ),
                                          actions: [
                                            TextButton(
                                              onPressed: () => Get.back(),
                                              child: const Text('Cancelar'),
                                            ),
                                            TextButton(
                                              onPressed: () {
                                                Get.back();
                                                controller.deletePaymentMethod(
                                                    method.id);
                                              },
                                              child: Text(
                                                'Eliminar',
                                                style: TextStyle(
                                                  color: Colors.red.shade600,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
              // Botón para agregar nuevo método
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.shade300,
                      blurRadius: 10,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () =>
                        _showAddPaymentMethodDialog(context, controller),
                    icon: const Icon(Icons.add),
                    label: const Text('Agregar Método de Pago'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.pink.shade600,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  void _showAddPaymentMethodDialog(
    BuildContext context,
    PaymentMethodsController controller,
  ) {
    controller.resetForm();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.9,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: Colors.grey.shade200),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Agregar Método de Pago',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.pink.shade700,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Get.back(),
                  ),
                ],
              ),
            ),
            // Formulario
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Número de tarjeta
                    Obx(() {
                      final cardNumberValue = controller.cardNumber.value;
                      final cardType = cardNumberValue.isNotEmpty
                          ? CardValidator.detectCardType(cardNumberValue)
                          : null;
                      final isValid = cardNumberValue.isNotEmpty
                          ? CardValidator.isValidCardNumber(cardNumberValue)
                          : null;

                      return TextFormField(
                        decoration: InputDecoration(
                          labelText: 'Número de tarjeta',
                          hintText: '1234 5678 9012 3456',
                          prefixIcon: Icon(Icons.credit_card,
                              color: Colors.pink.shade600),
                          suffixIcon:
                              cardType != null && cardType != 'Desconocida'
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
                          errorText:
                              cardNumberValue.isNotEmpty && isValid == false
                                  ? 'Número de tarjeta inválido'
                                  : null,
                        ),
                        keyboardType: TextInputType.number,
                        maxLength: 19,
                        onChanged: (value) {
                          final cleaned =
                              value.replaceAll(RegExp(r'[^\d]'), '');
                          if (cleaned.length <= 19) {
                            controller.cardNumber.value = cleaned;
                          }
                        },
                      );
                    }),
                    const SizedBox(height: 16),
                    // Nombre del titular
                    Obx(() {
                      final nameValue = controller.cardHolderName.value;
                      final isValid = nameValue.isNotEmpty
                          ? CardValidator.isValidCardHolderName(nameValue)
                          : null;

                      return TextFormField(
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
                          errorText: nameValue.isNotEmpty && isValid == false
                              ? 'Debe incluir nombre y apellido'
                              : null,
                        ),
                        textCapitalization: TextCapitalization.words,
                        onChanged: (value) =>
                            controller.cardHolderName.value = value,
                      );
                    }),
                    const SizedBox(height: 16),
                    // Fecha de expiración y CVV
                    Row(
                      children: [
                        Expanded(
                          child: Obx(() {
                            final expiryValue = controller.cardExpiry.value;
                            final isValid = expiryValue.isNotEmpty
                                ? CardValidator.isValidExpiryDate(expiryValue)
                                : null;

                            return TextFormField(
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
                                prefixIcon: Icon(Icons.lock,
                                    color: Colors.pink.shade600),
                                filled: true,
                                fillColor: Colors.white,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                errorText:
                                    cvvValue.isNotEmpty && isValid == false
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
                    const SizedBox(height: 16),
                    // Checkbox para método por defecto
                    Obx(() => CheckboxListTile(
                          title: const Text(
                              'Establecer como método de pago predeterminado'),
                          value: controller.isDefault.value,
                          onChanged: (value) =>
                              controller.isDefault.value = value ?? false,
                          activeColor: Colors.pink.shade600,
                        )),
                    const SizedBox(height: 16),
                    // Mensaje de error
                    Obx(() {
                      if (controller.error.value.isNotEmpty) {
                        return Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.red.shade50,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.red.shade200),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.error,
                                  color: Colors.red.shade600, size: 20),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  controller.error.value,
                                  style: TextStyle(color: Colors.red.shade700),
                                ),
                              ),
                            ],
                          ),
                        );
                      }
                      return const SizedBox.shrink();
                    }),
                  ],
                ),
              ),
            ),
            // Botones
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border(
                  top: BorderSide(color: Colors.grey.shade200),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Get.back(),
                      child: const Text('Cancelar'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: Obx(() => ElevatedButton(
                          onPressed: controller.isLoading.value
                              ? null
                              : () => controller.addPaymentMethod(),
                          child: controller.isLoading.value
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child:
                                      CircularProgressIndicator(strokeWidth: 2),
                                )
                              : const Text('Guardar'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.pink.shade600,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        )),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

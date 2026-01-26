class CardValidator {
  /// Valida el número de tarjeta usando el algoritmo de Luhn
  static bool isValidCardNumber(String cardNumber) {
    // Eliminar espacios y caracteres no numéricos
    final cleaned = cardNumber.replaceAll(RegExp(r'[^\d]'), '');
    
    // Debe tener entre 13 y 19 dígitos
    if (cleaned.length < 13 || cleaned.length > 19) {
      return false;
    }
    
    // Algoritmo de Luhn
    int sum = 0;
    bool alternate = false;
    
    // Recorrer de derecha a izquierda
    for (int i = cleaned.length - 1; i >= 0; i--) {
      int digit = int.parse(cleaned[i]);
      
      if (alternate) {
        digit *= 2;
        if (digit > 9) {
          digit = (digit % 10) + 1;
        }
      }
      
      sum += digit;
      alternate = !alternate;
    }
    
    return sum % 10 == 0;
  }
  
  /// Detecta el tipo de tarjeta basado en el número
  static String? detectCardType(String cardNumber) {
    final cleaned = cardNumber.replaceAll(RegExp(r'[^\d]'), '');
    
    if (cleaned.isEmpty) return null;
    
    // Visa: empieza con 4
    if (RegExp(r'^4').hasMatch(cleaned)) {
      return 'Visa';
    }
    
    // Mastercard: empieza con 5 o 2
    if (RegExp(r'^5[1-5]').hasMatch(cleaned) || RegExp(r'^2[2-7]').hasMatch(cleaned)) {
      return 'Mastercard';
    }
    
    // American Express: empieza con 34 o 37
    if (RegExp(r'^3[47]').hasMatch(cleaned)) {
      return 'American Express';
    }
    
    // Discover: empieza con 6
    if (RegExp(r'^6').hasMatch(cleaned)) {
      return 'Discover';
    }
    
    return 'Desconocida';
  }
  
  /// Valida la fecha de expiración (MM/AA)
  static bool isValidExpiryDate(String expiry) {
    if (!RegExp(r'^\d{2}/\d{2}$').hasMatch(expiry)) {
      return false;
    }
    
    final parts = expiry.split('/');
    final month = int.tryParse(parts[0]);
    final year2Digits = int.tryParse(parts[1]);
    
    if (month == null || year2Digits == null) {
      return false;
    }
    
    // Validar mes (1-12)
    if (month < 1 || month > 12) {
      return false;
    }
    
    // Validar que no esté vencida
    final now = DateTime.now();
    final currentYear = now.year;
    final currentMonth = now.month;
    
    // Convertir año de 2 dígitos a año completo
    // Intentar primero el mismo siglo (2000 + año2digitos)
    final currentCentury = (currentYear ~/ 100) * 100;
    int fullYear = currentCentury + year2Digits;
    
    // Si el año resultante está vencido, intentar el próximo siglo (2100 + año2digitos)
    // Esto permite que fechas como 12/25 funcionen si estamos en 2026 (sería 2125, pero muy lejano)
    // O si estamos en 2024, 12/25 sería 2025 (válido)
    if (fullYear < currentYear || (fullYear == currentYear && month < currentMonth)) {
      // Si está vencido en el mismo siglo, intentar el próximo siglo
      fullYear = (currentCentury + 100) + year2Digits;
      
      // Si el próximo siglo también está muy lejano (> 20 años), rechazar
      if (fullYear > currentYear + 20) {
        return false;
      }
    }
    
    // Validar que no esté vencida (después de la conversión)
    if (fullYear < currentYear) {
      return false; // Año vencido
    }
    
    if (fullYear == currentYear && month < currentMonth) {
      return false; // Mes vencido en el año actual
    }
    
    // Validar que no sea más de 20 años en el futuro (protección contra errores)
    if (fullYear > currentYear + 20) {
      return false;
    }
    
    return true;
  }
  
  /// Valida el CVV
  static bool isValidCVV(String cvv, String? cardType) {
    final cleaned = cvv.replaceAll(RegExp(r'[^\d]'), '');
    
    // American Express tiene CVV de 4 dígitos, otras tarjetas tienen 3
    if (cardType == 'American Express') {
      return cleaned.length == 4;
    }
    
    return cleaned.length == 3;
  }
  
  /// Valida el nombre del titular
  static bool isValidCardHolderName(String name) {
    final cleaned = name.trim();
    
    // Debe tener al menos 2 caracteres
    if (cleaned.length < 2) {
      return false;
    }
    
    // Debe tener máximo 50 caracteres
    if (cleaned.length > 50) {
      return false;
    }
    
    // Solo debe contener letras, espacios, guiones y apóstrofes
    if (!RegExp(r"^[a-zA-ZáéíóúÁÉÍÓÚñÑüÜ\s\-']+$").hasMatch(cleaned)) {
      return false;
    }
    
    // Debe tener al menos un espacio (nombre y apellido)
    if (!cleaned.contains(' ')) {
      return false;
    }
    
    return true;
  }
  
  /// Valida todos los campos de la tarjeta
  static Map<String, String?> validateCard({
    required String cardNumber,
    required String cardHolderName,
    required String expiry,
    required String cvv,
  }) {
    final errors = <String, String?>{};
    
    // Validar número de tarjeta
    if (cardNumber.isEmpty) {
      errors['cardNumber'] = 'El número de tarjeta es requerido';
    } else if (!isValidCardNumber(cardNumber)) {
      errors['cardNumber'] = 'El número de tarjeta no es válido';
    }
    
    // Validar nombre del titular
    if (cardHolderName.isEmpty) {
      errors['cardHolderName'] = 'El nombre del titular es requerido';
    } else if (!isValidCardHolderName(cardHolderName)) {
      errors['cardHolderName'] = 'El nombre debe incluir nombre y apellido';
    }
    
    // Validar fecha de expiración
    if (expiry.isEmpty) {
      errors['expiry'] = 'La fecha de expiración es requerida';
    } else if (!isValidExpiryDate(expiry)) {
      errors['expiry'] = 'La fecha de expiración no es válida o está vencida';
    }
    
    // Validar CVV
    final cardType = detectCardType(cardNumber);
    if (cvv.isEmpty) {
      errors['cvv'] = 'El CVV es requerido';
    } else if (!isValidCVV(cvv, cardType)) {
      errors['cvv'] = cardType == 'American Express' 
          ? 'El CVV debe tener 4 dígitos' 
          : 'El CVV debe tener 3 dígitos';
    }
    
    return errors;
  }
  
  /// Formatea el número de tarjeta con espacios cada 4 dígitos
  static String formatCardNumber(String cardNumber) {
    final cleaned = cardNumber.replaceAll(RegExp(r'[^\d]'), '');
    return cleaned.replaceAllMapped(
      RegExp(r'.{4}'),
      (match) => '${match.group(0)} ',
    ).trim();
  }
  
  /// Enmascara el número de tarjeta mostrando solo los últimos 4 dígitos
  static String maskCardNumber(String cardNumber) {
    final cleaned = cardNumber.replaceAll(RegExp(r'[^\d]'), '');
    if (cleaned.length < 4) {
      return cleaned;
    }
    final last4 = cleaned.substring(cleaned.length - 4);
    return '**** **** **** $last4';
  }
}


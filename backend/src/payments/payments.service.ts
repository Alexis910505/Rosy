import { Injectable, BadRequestException } from '@nestjs/common';
import { ValidateCardDto } from './dto/validate-card.dto';

@Injectable()
export class PaymentsService {
  /**
   * Valida una tarjeta de crédito usando el algoritmo de Luhn
   * y otras validaciones básicas.
   * 
   * NOTA: Esta es una validación básica del formato.
   * Para verificar que la tarjeta existe realmente y prevenir fraude,
   * se debe integrar con un servicio de pago como Stripe, PayPal, etc.
   */
  async validateCard(validateCardDto: ValidateCardDto) {
    const { cardNumber, expiry, cvv, cardHolderName } = validateCardDto;

    // Validar algoritmo de Luhn
    if (!this.isValidLuhn(cardNumber)) {
      throw new BadRequestException('El número de tarjeta no es válido');
    }

    // Validar fecha de expiración
    if (!this.isValidExpiryDate(expiry)) {
      throw new BadRequestException('La fecha de expiración no es válida o está vencida');
    }

    // Validar CVV
    const cardType = this.detectCardType(cardNumber);
    if (!this.isValidCVV(cvv, cardType)) {
      throw new BadRequestException(
        cardType === 'American Express'
          ? 'El CVV debe tener 4 dígitos para American Express'
          : 'El CVV debe tener 3 dígitos',
      );
    }

    // Validar nombre del titular
    if (!this.isValidCardHolderName(cardHolderName)) {
      throw new BadRequestException('El nombre del titular debe incluir nombre y apellido');
    }

    // Si todas las validaciones pasan, retornar éxito
    // En producción, aquí se haría una verificación real con un servicio de pago
    return {
      valid: true,
      cardType: cardType,
      message: 'Tarjeta válida',
      // NOTA: En producción, aquí se podría hacer una verificación con Stripe/PayPal
      // para confirmar que la tarjeta existe y tiene fondos disponibles
    };
  }

  /**
   * Algoritmo de Luhn para validar números de tarjeta
   */
  private isValidLuhn(cardNumber: string): boolean {
    const cleaned = cardNumber.replace(/\D/g, '');
    
    if (cleaned.length < 13 || cleaned.length > 19) {
      return false;
    }

    let sum = 0;
    let alternate = false;

    for (let i = cleaned.length - 1; i >= 0; i--) {
      let digit = parseInt(cleaned[i], 10);

      if (alternate) {
        digit *= 2;
        if (digit > 9) {
          digit = (digit % 10) + 1;
        }
      }

      sum += digit;
      alternate = !alternate;
    }

    return sum % 10 === 0;
  }

  /**
   * Detecta el tipo de tarjeta basado en el número
   */
  private detectCardType(cardNumber: string): string {
    const cleaned = cardNumber.replace(/\D/g, '');

    if (/^4/.test(cleaned)) {
      return 'Visa';
    }
    if (/^5[1-5]/.test(cleaned) || /^2[2-7]/.test(cleaned)) {
      return 'Mastercard';
    }
    if (/^3[47]/.test(cleaned)) {
      return 'American Express';
    }
    if (/^6/.test(cleaned)) {
      return 'Discover';
    }

    return 'Desconocida';
  }

  /**
   * Valida la fecha de expiración
   */
  private isValidExpiryDate(expiry: string): boolean {
    const match = expiry.match(/^(\d{2})\/(\d{2})$/);
    if (!match) {
      return false;
    }

    const month = parseInt(match[1], 10);
    const year2Digits = parseInt(match[2], 10);

    if (month < 1 || month > 12) {
      return false;
    }

    const now = new Date();
    const currentYear = now.getFullYear();
    const currentYear2Digits = currentYear % 100;
    const currentMonth = now.getMonth() + 1;

    // Convertir año de 2 dígitos a año completo
    // Intentar primero el mismo siglo, luego el próximo si es necesario
    const currentCentury = Math.floor(currentYear / 100) * 100;
    let fullYear = currentCentury + year2Digits;

    // Si el año resultante está vencido, intentar el próximo siglo
    if (fullYear < currentYear || (fullYear === currentYear && month < currentMonth)) {
      // Si está vencido en el mismo siglo, intentar el próximo siglo
      fullYear = (currentCentury + 100) + year2Digits;
    }

    // Validar que no esté vencida
    if (fullYear < currentYear) {
      return false;
    }

    if (fullYear === currentYear && month < currentMonth) {
      return false;
    }

    // No más de 20 años en el futuro
    if (fullYear > currentYear + 20) {
      return false;
    }

    return true;
  }

  /**
   * Valida el CVV
   */
  private isValidCVV(cvv: string, cardType: string): boolean {
    const cleaned = cvv.replace(/\D/g, '');
    
    if (cardType === 'American Express') {
      return cleaned.length === 4;
    }

    return cleaned.length === 3;
  }

  /**
   * Valida el nombre del titular
   */
  private isValidCardHolderName(name: string): boolean {
    const cleaned = name.trim();
    
    if (cleaned.length < 2 || cleaned.length > 50) {
      return false;
    }

    // Debe contener al menos un espacio (nombre y apellido)
    if (!cleaned.includes(' ')) {
      return false;
    }

    // Solo letras, espacios, guiones y apóstrofes
    if (!/^[a-zA-ZáéíóúÁÉÍÓÚñÑüÜ\s\-']+$/.test(cleaned)) {
      return false;
    }

    return true;
  }
}


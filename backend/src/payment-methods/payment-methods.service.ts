import { Injectable, NotFoundException, BadRequestException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository, Not } from 'typeorm';
import { PaymentMethod, PaymentMethodType } from '../entities/payment-method.entity';
import { CreatePaymentMethodDto } from './dto/create-payment-method.dto';
import { UpdatePaymentMethodDto } from './dto/update-payment-method.dto';
import { PaymentsService } from '../payments/payments.service';

@Injectable()
export class PaymentMethodsService {
  constructor(
    @InjectRepository(PaymentMethod)
    private paymentMethodRepository: Repository<PaymentMethod>,
    private paymentsService: PaymentsService,
  ) {}

  async create(userId: string, createDto: CreatePaymentMethodDto) {
    // Validar la tarjeta primero
    await this.paymentsService.validateCard({
      cardNumber: createDto.cardNumber,
      cardHolderName: createDto.cardHolderName,
      expiry: createDto.expiry,
      cvv: createDto.cvv,
    });

    // Extraer últimos 4 dígitos
    const last4 = createDto.cardNumber.slice(-4);

    // Detectar tipo de tarjeta
    const cardType = this.detectCardType(createDto.cardNumber);

    // Si se marca como default, quitar default de otros métodos
    if (createDto.is_default !== false) {
      await this.paymentMethodRepository.update(
        { user_id: userId, is_default: true },
        { is_default: false },
      );
    }

    // Si es el primer método de pago, hacerlo default automáticamente
    const existingCount = await this.paymentMethodRepository.count({
      where: { user_id: userId, is_active: true },
    });

    const isDefault = existingCount === 0 || createDto.is_default === true;

    const paymentMethod = this.paymentMethodRepository.create({
      user_id: userId,
      type: PaymentMethodType.CARD,
      last4,
      card_type: cardType,
      expiry: createDto.expiry,
      card_holder_name: createDto.cardHolderName,
      is_default: isDefault,
      is_active: true,
    });

    return this.paymentMethodRepository.save(paymentMethod);
  }

  async findAll(userId: string) {
    return this.paymentMethodRepository.find({
      where: { user_id: userId, is_active: true },
      order: { is_default: 'DESC', created_at: 'DESC' },
    });
  }

  async findOne(id: string, userId: string) {
    const paymentMethod = await this.paymentMethodRepository.findOne({
      where: { id, user_id: userId },
    });

    if (!paymentMethod) {
      throw new NotFoundException('Método de pago no encontrado');
    }

    return paymentMethod;
  }

  async findDefault(userId: string) {
    return this.paymentMethodRepository.findOne({
      where: { user_id: userId, is_default: true, is_active: true },
    });
  }

  async update(id: string, userId: string, updateDto: UpdatePaymentMethodDto) {
    const paymentMethod = await this.findOne(id, userId);

    // Si se marca como default, quitar default de otros métodos
    if (updateDto.is_default === true) {
      await this.paymentMethodRepository.update(
        { user_id: userId, is_default: true },
        { is_default: false },
      );
    }

    Object.assign(paymentMethod, updateDto);
    return this.paymentMethodRepository.save(paymentMethod);
  }

  async remove(id: string, userId: string) {
    const paymentMethod = await this.findOne(id, userId);

    // No permitir eliminar si es el único método activo
    const activeCount = await this.paymentMethodRepository.count({
      where: { user_id: userId, is_active: true },
    });

    if (activeCount === 1) {
      throw new BadRequestException('No puedes eliminar tu único método de pago');
    }

    // Si era el default, asignar otro como default
    if (paymentMethod.is_default) {
      const anotherMethod = await this.paymentMethodRepository.findOne({
        where: { user_id: userId, is_active: true, id: Not(id) },
      });

      if (anotherMethod) {
        anotherMethod.is_default = true;
        await this.paymentMethodRepository.save(anotherMethod);
      }
    }

    // Soft delete
    paymentMethod.is_active = false;
    return this.paymentMethodRepository.save(paymentMethod);
  }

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
}


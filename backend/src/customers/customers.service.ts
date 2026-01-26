import { Injectable, NotFoundException, ForbiddenException, ConflictException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import * as bcrypt from 'bcrypt';
import { User } from '../entities/user.entity';
import { CreateCustomerDto } from './dto/create-customer.dto';

@Injectable()
export class CustomersService {
  constructor(
    @InjectRepository(User)
    private userRepository: Repository<User>,
  ) {}

  async findAll(businessId: string | null) {
    const where: any = { role: 'customer' };
    
    if (businessId) {
      where.business_id = businessId;
    }

    const customers = await this.userRepository.find({
      where,
      relations: ['business'],
      order: { name: 'ASC' },
    });

    return customers.map(customer => {
      const { password_hash, ...result } = customer;
      return result;
    });
  }

  async findOne(id: string, businessId: string | null) {
    const where: any = { id, role: 'customer' };
    
    if (businessId) {
      where.business_id = businessId;
    }

    const customer = await this.userRepository.findOne({
      where,
      relations: ['business', 'appointments'],
    });

    if (!customer) {
      throw new NotFoundException('Cliente no encontrado');
    }

    const { password_hash, ...result } = customer;
    return result;
  }

  async update(id: string, updateData: Partial<User> & { password?: string }, businessId: string | null) {
    const customer = await this.findOne(id, businessId);
    
    // No permitir cambiar el rol a través de este endpoint
    if (updateData.role && updateData.role !== 'customer') {
      throw new ForbiddenException('No se puede cambiar el rol de un cliente');
    }

    // No permitir cambiar business_id
    if (updateData.business_id) {
      delete updateData.business_id;
    }

    // No permitir cambiar is_temporary - es un campo automático que solo se establece al crear
    if (updateData.is_temporary !== undefined) {
      delete updateData.is_temporary;
    }

    // Si se proporciona una nueva contraseña, hashearla
    if (updateData.password) {
      const password_hash = await bcrypt.hash(updateData.password, 10);
      delete (updateData as any).password;
      (customer as any).password_hash = password_hash;
    }

    // Verificar que email o phone no existan en este business (si se están actualizando)
    if (updateData.email && updateData.email !== customer.email) {
      const existingUser = await this.userRepository.findOne({
        where: { business_id: customer.business_id, email: updateData.email },
      });
      if (existingUser) {
        throw new ConflictException('Email ya está registrado en esta agencia');
      }
    }

    if (updateData.phone && updateData.phone !== customer.phone) {
      const existingUser = await this.userRepository.findOne({
        where: { business_id: customer.business_id, phone: updateData.phone },
      });
      if (existingUser) {
        throw new ConflictException('Teléfono ya está registrado en esta agencia');
      }
    }

    Object.assign(customer, updateData);
    const updated = await this.userRepository.save(customer);
    
    const { password_hash, ...result } = updated;
    return result;
  }

  async create(createCustomerDto: CreateCustomerDto, businessId: string) {
    // Verificar que email o phone no existan en este business
    if (createCustomerDto.email) {
      const existingUser = await this.userRepository.findOne({
        where: { business_id: businessId, email: createCustomerDto.email },
      });
      if (existingUser) {
        throw new ConflictException('Email ya está registrado en esta agencia');
      }
    }

    if (createCustomerDto.phone) {
      const existingUser = await this.userRepository.findOne({
        where: { business_id: businessId, phone: createCustomerDto.phone },
      });
      if (existingUser) {
        throw new ConflictException('Teléfono ya está registrado en esta agencia');
      }
    }

    // Verificar que al menos email o phone estén presentes
    if (!createCustomerDto.email && !createCustomerDto.phone) {
      throw new ConflictException('Debe proporcionar al menos un email o teléfono');
    }

    const password_hash = await bcrypt.hash(createCustomerDto.password, 10);

    const customer = this.userRepository.create({
      name: createCustomerDto.name,
      email: createCustomerDto.email || null,
      phone: createCustomerDto.phone || null,
      password_hash,
      business_id: businessId,
      role: 'customer',
      is_active: true,
      is_temporary: true, // Los clientes creados desde el backoffice son siempre temporales
    });

    const saved = await this.userRepository.save(customer);
    const { password_hash: _, ...result } = saved;
    return result;
  }

  async getCustomerAppointments(id: string, businessId: string | null) {
    const customer = await this.findOne(id, businessId);
    
    const userWithAppointments = await this.userRepository.findOne({
      where: { id, role: 'customer' },
      relations: [
        'appointments',
        'appointments.provider',
        'appointments.appointment_services',
        'appointments.appointment_services.service',
      ],
    });

    return userWithAppointments?.appointments || [];
  }
}


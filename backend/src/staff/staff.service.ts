import {
  Injectable,
  NotFoundException,
  ConflictException,
  BadRequestException,
} from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository, In } from 'typeorm';
import * as bcrypt from 'bcrypt';
import { User } from '../entities/user.entity';
import { StaffService as StaffServiceEntity } from '../entities/staff-service.entity';
import { Service } from '../entities/service.entity';
import { CreateStaffDto } from './dto/create-staff.dto';
import { UpdateStaffDto } from './dto/update-staff.dto';

@Injectable()
export class StaffService {
  constructor(
    @InjectRepository(User)
    private userRepository: Repository<User>,
    @InjectRepository(StaffServiceEntity)
    private staffServiceRepository: Repository<StaffServiceEntity>,
    @InjectRepository(Service)
    private serviceRepository: Repository<Service>,
  ) {}

  async create(createStaffDto: CreateStaffDto, businessId: string) {
    if (!businessId) {
      throw new BadRequestException('Business ID is required');
    }

    // Verificar que el email no exista en este business para roles de empleado
    const existing = await this.userRepository.findOne({
      where: { 
        business_id: businessId, 
        email: createStaffDto.email,
        role: In(['admin', 'moderator', 'employee']),
      },
    });

    if (existing) {
      throw new ConflictException('Email already registered for this business');
    }

    const password_hash = await bcrypt.hash(createStaffDto.password, 10);

    const user = this.userRepository.create({
      ...createStaffDto,
      business_id: businessId,
      password_hash,
      role: createStaffDto.role || 'employee', // Default a 'employee' si no se especifica
    });

    const saved = await this.userRepository.save(user);
    const { password_hash: _, ...result } = saved;
    return result;
  }

  async findAll(businessId: string) {
    const users = await this.userRepository.find({
      where: { 
        business_id: businessId,
        role: In(['admin', 'moderator', 'employee']),
      },
      order: { name: 'ASC' },
    });
    
    return users.map(user => {
      const { password_hash, ...result } = user;
      return result;
    });
  }

  async findActive(businessId: string) {
    const users = await this.userRepository.find({
      where: { 
        business_id: businessId, 
        is_active: true,
        role: In(['admin', 'moderator', 'employee']),
      },
      order: { name: 'ASC' },
      relations: ['business'], // Incluir relación con business para consistencia
    });
    
    return users.map(user => {
      const { password_hash, ...result } = user;
      return result;
    });
  }

  async findAllForSuperAdmin() {
    const users = await this.userRepository.find({
      where: {
        role: In(['admin', 'moderator', 'employee']),
      },
      order: { name: 'ASC' },
      relations: ['business'],
    });
    
    return users.map(user => {
      const { password_hash, ...result } = user;
      return result;
    });
  }

  async findOneForSuperAdmin(id: string) {
    const user = await this.userRepository.findOne({
      where: { 
        id,
        role: In(['admin', 'moderator', 'employee']),
      },
      relations: ['working_hours', 'staff_services', 'staff_services.service', 'business'],
    });

    if (!user) {
      throw new NotFoundException('Employee not found');
    }

    const { password_hash, ...result } = user;
    return result;
  }

  async findOne(id: string, businessId: string) {
    const user = await this.userRepository.findOne({
      where: { 
        id, 
        business_id: businessId,
        role: In(['admin', 'moderator', 'employee']),
      },
      relations: ['working_hours', 'staff_services', 'staff_services.service'],
    });

    if (!user) {
      throw new NotFoundException('Employee not found');
    }

    const { password_hash, ...result } = user;
    return result;
  }

  async update(id: string, updateStaffDto: UpdateStaffDto, businessId: string) {
    const user = await this.findOne(id, businessId);

    if (updateStaffDto.password) {
      const password_hash = await bcrypt.hash(updateStaffDto.password, 10);
      delete updateStaffDto.password;
      Object.assign(user, { ...updateStaffDto, password_hash });
    } else {
      Object.assign(user, updateStaffDto);
    }

    const saved = await this.userRepository.save(user);
    const { password_hash, ...result } = saved;
    return result;
  }

  async remove(id: string, businessId: string) {
    const result = await this.userRepository.delete({ 
      id, 
      business_id: businessId,
      role: In(['admin', 'moderator', 'employee']),
    });
    
    if (result.affected === 0) {
      throw new NotFoundException('Employee not found');
    }
    
    return { message: 'Employee deleted successfully' };
  }

  async assignServiceToStaff(userId: string, serviceId: string, businessId: string) {
    // Verificar que el trabajador existe y pertenece al negocio
    const user = await this.userRepository.findOne({
      where: {
        id: userId,
        business_id: businessId,
        role: In(['admin', 'moderator', 'employee']),
      },
    });

    if (!user) {
      throw new NotFoundException('Employee not found');
    }

    // Verificar que el servicio existe y pertenece al negocio (o es global)
    const service = await this.serviceRepository.findOne({
      where: [
        { id: serviceId, business_id: businessId },
        { id: serviceId, business_id: null }, // Servicios globales
      ],
    });

    if (!service) {
      throw new NotFoundException('Service not found or not available for this business');
    }

    // Verificar que no existe ya la relación
    const existing = await this.staffServiceRepository.findOne({
      where: { user_id: userId, service_id: serviceId },
    });

    if (existing) {
      throw new ConflictException('Service is already assigned to this employee');
    }

    // Crear la relación
    const staffService = this.staffServiceRepository.create({
      user_id: userId,
      service_id: serviceId,
    });

    return this.staffServiceRepository.save(staffService);
  }

  async unassignServiceFromStaff(userId: string, serviceId: string, businessId: string) {
    // Verificar que el trabajador existe y pertenece al negocio
    const user = await this.userRepository.findOne({
      where: {
        id: userId,
        business_id: businessId,
        role: In(['admin', 'moderator', 'employee']),
      },
    });

    if (!user) {
      throw new NotFoundException('Employee not found');
    }

    // Eliminar la relación
    const result = await this.staffServiceRepository.delete({
      user_id: userId,
      service_id: serviceId,
    });

    if (result.affected === 0) {
      throw new NotFoundException('Service assignment not found');
    }

    return { message: 'Service unassigned successfully' };
  }

  async getStaffServices(userId: string, businessId: string) {
    // Verificar que el trabajador existe y pertenece al negocio
    const user = await this.userRepository.findOne({
      where: {
        id: userId,
        business_id: businessId,
        role: In(['admin', 'moderator', 'employee']),
      },
    });

    if (!user) {
      throw new NotFoundException('Employee not found');
    }

    // Obtener todos los servicios asignados al trabajador con la relación completa
    const staffServices = await this.staffServiceRepository.find({
      where: { user_id: userId },
      relations: ['service'],
    });

    // Devolver los objetos StaffService completos para que el frontend tenga acceso a id, service_id y service
    return staffServices;
  }
}


import {
  Injectable,
  NotFoundException,
  ConflictException,
} from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository, In } from 'typeorm';
import { Business } from '../entities/business.entity';
import { User } from '../entities/user.entity';
import { Service } from '../entities/service.entity';
import { CreateBusinessDto } from './dto/create-business.dto';
import { UpdateBusinessDto } from './dto/update-business.dto';

@Injectable()
export class BusinessesService {
  constructor(
    @InjectRepository(Business)
    private businessRepository: Repository<Business>,
    @InjectRepository(User)
    private userRepository: Repository<User>,
    @InjectRepository(Service)
    private serviceRepository: Repository<Service>,
  ) {}

  async create(createBusinessDto: CreateBusinessDto) {
    // Normalizar el código a minúsculas
    const normalizedCode = createBusinessDto.code.toLowerCase().trim();

    // Verificar que el código no exista
    const existingByCode = await this.businessRepository.findOne({
      where: { code: normalizedCode },
    });
    if (existingByCode) {
      throw new ConflictException('El código ya está en uso. Por favor, elige otro código.');
    }

    // Verificar que el email no exista
    const existingByEmail = await this.businessRepository.findOne({
      where: { email: createBusinessDto.email.toLowerCase().trim() },
    });
    if (existingByEmail) {
      throw new ConflictException('El email ya está registrado. Por favor, usa otro email.');
    }

    // Crear con código normalizado
    const business = this.businessRepository.create({
      ...createBusinessDto,
      code: normalizedCode,
      email: createBusinessDto.email.toLowerCase().trim(),
    });
    return this.businessRepository.save(business);
  }

  async checkCodeAvailability(code: string): Promise<{ available: boolean; message?: string }> {
    if (!code || code.trim().length === 0) {
      return {
        available: false,
        message: 'El código no puede estar vacío',
      };
    }

    const normalizedCode = code.toLowerCase().trim();
    
    // Validar formato
    if (!/^[a-z0-9-]+$/.test(normalizedCode)) {
      return {
        available: false,
        message: 'El código solo puede contener letras minúsculas, números y guiones',
      };
    }

    const existing = await this.businessRepository.findOne({
      where: { code: normalizedCode },
    });

    if (existing) {
      return {
        available: false,
        message: 'Este código ya está en uso',
      };
    }

    return {
      available: true,
      message: 'Código disponible',
    };
  }

  async findAll() {
    return this.businessRepository.find({
      order: { name: 'ASC' },
    });
  }

  async findOne(id: string) {
    const business = await this.businessRepository.findOne({
      where: { id },
    });

    if (!business) {
      throw new NotFoundException('Business not found');
    }

    return business;
  }

  async update(id: string, updateBusinessDto: UpdateBusinessDto) {
    const business = await this.findOne(id);

    // Verificar que el código no exista en otro business
    if (updateBusinessDto.code) {
      const normalizedCode = updateBusinessDto.code.toLowerCase().trim();
      if (normalizedCode !== business.code) {
        const existingByCode = await this.businessRepository.findOne({
          where: { code: normalizedCode },
        });
        if (existingByCode) {
          throw new ConflictException('El código ya está en uso. Por favor, elige otro código.');
        }
        updateBusinessDto.code = normalizedCode;
      }
    }

    // Verificar que el email no exista en otro business
    if (updateBusinessDto.email) {
      const normalizedEmail = updateBusinessDto.email.toLowerCase().trim();
      if (normalizedEmail !== business.email) {
        const existingByEmail = await this.businessRepository.findOne({
          where: { email: normalizedEmail },
        });
        if (existingByEmail) {
          throw new ConflictException('El email ya está registrado. Por favor, usa otro email.');
        }
        updateBusinessDto.email = normalizedEmail;
      }
    }

    Object.assign(business, updateBusinessDto);
    return this.businessRepository.save(business);
  }

  async remove(id: string) {
    const business = await this.findOne(id);
    await this.businessRepository.remove(business);
    return { message: 'Business deleted successfully' };
  }

  async getBusinessStaff(businessId: string) {
    await this.findOne(businessId); // Verificar que existe
    return this.userRepository.find({
      where: { 
        business_id: businessId,
        role: In(['admin', 'moderator', 'employee']),
      },
      order: { name: 'ASC' },
      select: ['id', 'name', 'email', 'phone', 'role', 'is_active', 'photo_url', 'created_at', 'updated_at'],
    });
  }

  async getBusinessServices(businessId: string) {
    await this.findOne(businessId); // Verificar que existe
    return this.serviceRepository.find({
      where: { business_id: businessId },
      relations: ['business'], // Incluir información de la agencia
      order: { name: 'ASC' },
    });
  }

  async assignStaffToBusiness(businessId: string, staffId: string) {
    const business = await this.findOne(businessId);
    const user = await this.userRepository.findOne({ 
      where: { 
        id: staffId,
        role: In(['admin', 'moderator', 'employee']),
      } 
    });

    if (!user) {
      throw new NotFoundException('Employee not found');
    }

    // Verificar que el email no exista en este business
    const existingUser = await this.userRepository.findOne({
      where: { 
        business_id: businessId, 
        email: user.email,
        role: In(['admin', 'moderator', 'employee']),
      },
    });

    if (existingUser && existingUser.id !== staffId) {
      throw new ConflictException('Ya existe un empleado con este email en esta agencia');
    }

    user.business_id = businessId;
    const saved = await this.userRepository.save(user);
    const { password_hash, ...result } = saved;
    return result;
  }

  async assignServiceToBusiness(businessId: string, serviceId: string) {
    const business = await this.findOne(businessId);
    const service = await this.serviceRepository.findOne({ where: { id: serviceId } });

    if (!service) {
      throw new NotFoundException('Service not found');
    }

    service.business_id = businessId;
    return this.serviceRepository.save(service);
  }

  async unassignStaffFromBusiness(businessId: string, staffId: string) {
    const user = await this.userRepository.findOne({
      where: { 
        id: staffId, 
        business_id: businessId,
        role: In(['admin', 'moderator', 'employee']),
      },
    });

    if (!user) {
      throw new NotFoundException('Employee not found or not assigned to this business');
    }

    // No podemos establecer business_id a null porque los empleados siempre deben tener business_id
    // En este caso, el empleado debe ser eliminado desde la gestión de staff o reasignado a otra agencia
    throw new ConflictException(
      'No se puede desasignar un empleado directamente. Para removerlo de esta agencia, debes eliminarlo desde la gestión de trabajadores o reasignarlo a otra agencia.',
    );
  }

  async unassignServiceFromBusiness(businessId: string, serviceId: string) {
    const service = await this.serviceRepository.findOne({
      where: { id: serviceId, business_id: businessId },
    });

    if (!service) {
      throw new NotFoundException('Service not found or not assigned to this business');
    }

    // Hacer el servicio global (business_id = null)
    service.business_id = null;
    return this.serviceRepository.save(service);
  }

  async getAllStaff() {
    const users = await this.userRepository.find({
      where: {
        role: In(['admin', 'moderator', 'employee']),
      },
      order: { name: 'ASC' },
      relations: ['business'],
      select: ['id', 'name', 'email', 'phone', 'role', 'is_active', 'photo_url', 'business_id', 'created_at', 'updated_at'],
    });
    
    return users.map(user => {
      const { password_hash, ...result } = user;
      return result;
    });
  }

  async getAllServices() {
    return this.serviceRepository.find({
      order: { name: 'ASC' },
      relations: ['business'],
    });
  }
}


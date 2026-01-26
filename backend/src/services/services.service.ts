import {
  Injectable,
  NotFoundException,
  ForbiddenException,
} from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { Service } from '../entities/service.entity';
import { CreateServiceDto } from './dto/create-service.dto';
import { UpdateServiceDto } from './dto/update-service.dto';

@Injectable()
export class ServicesService {
  constructor(
    @InjectRepository(Service)
    private serviceRepository: Repository<Service>,
  ) {}

  async create(createServiceDto: CreateServiceDto, businessId: string | null) {
    // Log para depuración
    console.log('Creating service with businessId:', businessId);
    console.log('Service data:', createServiceDto);
    
    // Permitir crear servicios sin business_id (servicios globales)
    // Pero si hay businessId, asegurarse de usarlo
    const service = this.serviceRepository.create({
      ...createServiceDto,
      business_id: businessId || null,
    });

    const saved = await this.serviceRepository.save(service);
    console.log('Service created with business_id:', saved.business_id);
    return saved;
  }

  async findAll(businessId: string | null, category?: string) {
    const queryBuilder = this.serviceRepository.createQueryBuilder('service');
    
    // Si hay businessId, mostrar servicios de esa agencia Y servicios globales (sin business_id)
    if (businessId) {
      queryBuilder.where(
        '(service.business_id = :businessId OR service.business_id IS NULL)',
        { businessId }
      );
    } else {
      // Si no hay businessId, mostrar solo servicios globales
      queryBuilder.where('service.business_id IS NULL');
    }
    
    if (category) {
      queryBuilder.andWhere('service.category = :category', { category });
    }

    return queryBuilder.orderBy('service.name', 'ASC').getMany();
  }

  async findAllForSuperAdmin(category?: string) {
    // Retornar TODOS los servicios de TODAS las agencias para super_admin
    const queryBuilder = this.serviceRepository.createQueryBuilder('service')
      .leftJoinAndSelect('service.business', 'business')
      .where('service.is_active = :isActive', { isActive: true });
    
    if (category) {
      queryBuilder.andWhere('service.category = :category', { category });
    }

    return queryBuilder.orderBy('service.name', 'ASC').getMany();
  }

  async findActive(businessId: string | null) {
    const queryBuilder = this.serviceRepository.createQueryBuilder('service')
      .where('service.is_active = :isActive', { isActive: true });
    
    // Si hay businessId, mostrar servicios de esa agencia Y servicios globales (sin business_id)
    if (businessId) {
      queryBuilder.andWhere(
        '(service.business_id = :businessId OR service.business_id IS NULL)',
        { businessId }
      );
    } else {
      // Si no hay businessId, mostrar solo servicios globales
      queryBuilder.andWhere('service.business_id IS NULL');
    }
    
    const services = await queryBuilder.orderBy('service.name', 'ASC').getMany();
    
    // Log para depuración
    console.log(`[ServicesService.findActive] businessId: ${businessId}, found ${services.length} services`);
    console.log(`[ServicesService.findActive] Services breakdown:`);
    const withBusinessId = services.filter(s => s.business_id === businessId).length;
    const global = services.filter(s => s.business_id === null).length;
    console.log(`  - With business_id ${businessId}: ${withBusinessId}`);
    console.log(`  - Global (NULL): ${global}`);
    
    return services;
  }

  async findOne(id: string, businessId: string | null) {
    const queryBuilder = this.serviceRepository.createQueryBuilder('service')
      .where('service.id = :id', { id });
    
    // Si hay businessId, buscar servicios de esa agencia Y servicios globales (sin business_id)
    if (businessId) {
      queryBuilder.andWhere(
        '(service.business_id = :businessId OR service.business_id IS NULL)',
        { businessId }
      );
    } else {
      // Si no hay businessId, buscar solo servicios globales
      queryBuilder.andWhere('service.business_id IS NULL');
    }
    
    const service = await queryBuilder.getOne();

    if (!service) {
      throw new NotFoundException('Service not found');
    }

    return service;
  }

  async update(id: string, updateServiceDto: UpdateServiceDto, businessId: string | null) {
    const service = await this.findOne(id, businessId);

    // Si business_id está en el DTO, usarlo (permite asignar/desasignar servicios)
    // Si no está en el DTO, mantener el business_id actual del servicio
    const updateData: any = { ...updateServiceDto };
    
    // Si business_id está explícitamente en el DTO (incluso si es null), actualizarlo
    if ('business_id' in updateServiceDto) {
      updateData.business_id = updateServiceDto.business_id;
    }

    Object.assign(service, updateData);

    return this.serviceRepository.save(service);
  }

  async remove(id: string, businessId: string | null) {
    const service = await this.findOne(id, businessId);
    await this.serviceRepository.remove(service);
    return { message: 'Service deleted successfully' };
  }

  async getCategories(businessId: string | null) {
    const queryBuilder = this.serviceRepository.createQueryBuilder('service')
      .where('service.is_active = :isActive', { isActive: true })
      .select('service.category');
    
    // Si hay businessId, mostrar categorías de servicios de esa agencia Y servicios globales
    if (businessId) {
      queryBuilder.andWhere(
        '(service.business_id = :businessId OR service.business_id IS NULL)',
        { businessId }
      );
    } else {
      // Si no hay businessId, mostrar solo categorías de servicios globales
      queryBuilder.andWhere('service.business_id IS NULL');
    }
    
    const services = await queryBuilder.getMany();
    const categories = [...new Set(services.map((s) => s.category).filter(Boolean))];
    return categories;
  }

  async getCategoriesForSuperAdmin() {
    // Retornar TODAS las categorías de TODAS las agencias para super_admin
    const queryBuilder = this.serviceRepository.createQueryBuilder('service')
      .where('service.is_active = :isActive', { isActive: true })
      .select('service.category');
    
    const services = await queryBuilder.getMany();
    const categories = [...new Set(services.map((s) => s.category).filter(Boolean))];
    return categories;
  }
}


import {
  Controller,
  Get,
  Post,
  Patch,
  Param,
  Body,
  UseGuards,
  BadRequestException,
  ForbiddenException,
} from '@nestjs/common';
import { CustomersService } from './customers.service';
import { CreateCustomerDto } from './dto/create-customer.dto';
import { JwtAuthGuard } from '../common/guards/jwt-auth.guard';
import { AdminModeratorGuard } from '../common/guards/admin-moderator.guard';
import { Business } from '../common/decorators/business.decorator';
import { CurrentUser } from '../common/decorators/current-user.decorator';

@Controller('customers')
@UseGuards(JwtAuthGuard)
export class CustomersController {
  constructor(private readonly customersService: CustomersService) {}

  @UseGuards(AdminModeratorGuard)
  @Post()
  async create(
    @Body() createCustomerDto: CreateCustomerDto,
    @Business() businessId: string | null,
    @CurrentUser() user: any,
  ) {
    // Si es super_admin, necesita especificar business_id en el body
    if (user?.role === 'super_admin') {
      if (!createCustomerDto['business_id']) {
        throw new BadRequestException('Business ID is required for super admin');
      }
      return this.customersService.create(createCustomerDto, createCustomerDto['business_id']);
    }
    
    // Admin y moderator pueden crear clientes
    if (user?.role !== 'admin' && user?.role !== 'moderator') {
      throw new ForbiddenException('Solo los administradores y moderadores pueden crear clientes');
    }
    
    // Moderator crea clientes en su propia agencia
    if (!businessId) {
      throw new BadRequestException('Business ID is required');
    }
    
    // Verificar que el usuario pertenezca a ese negocio
    if (user.business_id !== businessId) {
      throw new ForbiddenException('No tienes permiso para crear clientes en otro negocio');
    }
    
    return this.customersService.create(createCustomerDto, businessId);
  }

  @Get()
  async findAll(@Business() businessId: string | null, @CurrentUser() user: any) {
    // Si es super_admin, puede ver todos los clientes
    if (user?.role === 'super_admin') {
      return this.customersService.findAll(null);
    }
    
    // Admin, moderator y employee pueden ver clientes de su negocio
    if (!businessId) {
      throw new BadRequestException('Business ID is required');
    }
    
    // Verificar que el usuario pertenezca a ese negocio
    if (user.business_id !== businessId) {
      throw new ForbiddenException('No tienes permiso para ver clientes de otro negocio');
    }
    
    return this.customersService.findAll(businessId);
  }

  @Get(':id')
  async findOne(
    @Param('id') id: string,
    @Business() businessId: string | null,
    @CurrentUser() user: any,
  ) {
    // Si es super_admin, puede ver cualquier cliente
    if (user?.role === 'super_admin') {
      return this.customersService.findOne(id, null);
    }
    
    // Admin y moderator solo pueden ver clientes de su negocio
    if (!businessId) {
      throw new BadRequestException('Business ID is required');
    }
    
    // Verificar que el usuario pertenezca a ese negocio
    if (user.business_id !== businessId) {
      throw new ForbiddenException('No tienes permiso para ver clientes de otro negocio');
    }
    
    return this.customersService.findOne(id, businessId);
  }

  @UseGuards(AdminModeratorGuard)
  @Patch(':id')
  async update(
    @Param('id') id: string,
    @Body() updateData: any,
    @Business() businessId: string | null,
    @CurrentUser() user: any,
  ) {
    // Si es super_admin, puede actualizar cualquier cliente
    if (user?.role === 'super_admin') {
      return this.customersService.update(id, updateData, null);
    }
    
    // Admin y moderator solo pueden actualizar clientes de su negocio
    if (!businessId) {
      throw new BadRequestException('Business ID is required');
    }
    
    // Verificar que el usuario pertenezca a ese negocio
    if (user.business_id !== businessId) {
      throw new ForbiddenException('No tienes permiso para actualizar clientes de otro negocio');
    }
    
    return this.customersService.update(id, updateData, businessId);
  }

  @Get(':id/appointments')
  async getCustomerAppointments(
    @Param('id') id: string,
    @Business() businessId: string | null,
    @CurrentUser() user: any,
  ) {
    // Si es super_admin, puede ver citas de cualquier cliente
    if (user?.role === 'super_admin') {
      return this.customersService.getCustomerAppointments(id, null);
    }
    
    // Admin y moderator solo pueden ver citas de clientes de su negocio
    if (!businessId) {
      throw new BadRequestException('Business ID is required');
    }
    
    // Verificar que el usuario pertenezca a ese negocio
    if (user.business_id !== businessId) {
      throw new ForbiddenException('No tienes permiso para ver citas de clientes de otro negocio');
    }
    
    return this.customersService.getCustomerAppointments(id, businessId);
  }
}


import {
  Controller,
  Get,
  Post,
  Body,
  Patch,
  Param,
  Delete,
  UseGuards,
  BadRequestException,
  ForbiddenException,
} from '@nestjs/common';
import { StaffService } from './staff.service';
import { CreateStaffDto } from './dto/create-staff.dto';
import { UpdateStaffDto } from './dto/update-staff.dto';
import { JwtAuthGuard } from '../common/guards/jwt-auth.guard';
import { AdminModeratorGuard } from '../common/guards/admin-moderator.guard';
import { Business } from '../common/decorators/business.decorator';
import { CurrentUser } from '../common/decorators/current-user.decorator';

@Controller('staff')
@UseGuards(JwtAuthGuard, AdminModeratorGuard) // Solo admin, moderator y super_admin pueden acceder
export class StaffController {
  constructor(private readonly staffService: StaffService) {}

  @Get()
  async findAll(@Business() businessId: string | null, @CurrentUser() user: any) {
    // Si es super_admin, retornar todos los empleados
    if (user?.role === 'super_admin') {
      return this.staffService.findAllForSuperAdmin();
    }
    
    // Admin y moderator solo pueden ver empleados de su negocio
    if (!businessId) {
      throw new BadRequestException('Business ID is required');
    }
    
    // Verificar que el usuario pertenezca a ese negocio
    if (user.business_id !== businessId) {
      throw new ForbiddenException('No tienes permiso para ver empleados de otro negocio');
    }
    
    return this.staffService.findActive(businessId);
  }

  @Get(':id')
  async findOne(@Param('id') id: string, @Business() businessId: string | null, @CurrentUser() user: any) {
    // Si es super_admin, puede ver cualquier empleado
    if (user?.role === 'super_admin') {
      return this.staffService.findOneForSuperAdmin(id);
    }
    
    // Admin y moderator solo pueden ver empleados de su negocio
    if (!businessId) {
      throw new BadRequestException('Business ID is required');
    }
    
    // Verificar que el usuario pertenezca a ese negocio
    if (user.business_id !== businessId) {
      throw new ForbiddenException('No tienes permiso para ver empleados de otro negocio');
    }
    
    return this.staffService.findOne(id, businessId);
  }

  @Post()
  async create(
    @Body() createStaffDto: CreateStaffDto,
    @Business() businessId: string | null,
    @CurrentUser() user: any,
  ) {
    let finalBusinessId = businessId;
    
    // Si el usuario es super_admin, puede especificar business_id en el body
    if (user?.role === 'super_admin') {
      if (createStaffDto.business_id) {
        finalBusinessId = createStaffDto.business_id;
      } else if (!finalBusinessId) {
        throw new BadRequestException('business_id es requerido para crear un empleado. Debes especificarlo en el body del request.');
      }
    } else {
      // Admin y moderator solo pueden crear empleados en su negocio
      if (!finalBusinessId) {
        throw new BadRequestException('No se pudo determinar la agencia. El usuario no tiene una agencia asociada o el token es inválido.');
      }
      
      // Verificar que el usuario pertenezca a ese negocio
      if (user.business_id !== finalBusinessId) {
        throw new ForbiddenException('No tienes permiso para crear empleados en otro negocio');
      }
    }
    
    // Remover business_id del DTO antes de pasarlo al servicio
    const { business_id, ...staffDto } = createStaffDto;
    
    return this.staffService.create(staffDto, finalBusinessId);
  }

  @Patch(':id')
  async update(
    @Param('id') id: string,
    @Body() updateStaffDto: UpdateStaffDto,
    @Business() businessId: string | null,
    @CurrentUser() user: any,
  ) {
    // Si es super_admin, puede actualizar cualquier empleado
    if (user?.role === 'super_admin') {
      // Para super_admin, necesitamos obtener el business_id del empleado
      const employee = await this.staffService.findOneForSuperAdmin(id);
      return this.staffService.update(id, updateStaffDto, employee.business_id);
    }
    
    // Admin y moderator solo pueden actualizar empleados de su negocio
    if (!businessId) {
      throw new BadRequestException('Business ID is required');
    }
    
    // Verificar que el usuario pertenezca a ese negocio
    if (user.business_id !== businessId) {
      throw new ForbiddenException('No tienes permiso para actualizar empleados de otro negocio');
    }

    // Validación: Moderador no puede editar administradores
    if (user?.role === 'moderator') {
      const employee = await this.staffService.findOne(id, businessId);
      if (employee.role === 'admin') {
        throw new ForbiddenException('No puedes editar un administrador');
      }
      // Moderador no puede cambiar el rol a admin
      if (updateStaffDto.role === 'admin') {
        throw new ForbiddenException('No puedes asignar el rol de administrador');
      }
    }
    
    return this.staffService.update(id, updateStaffDto, businessId);
  }

  @Delete(':id')
  async remove(
    @Param('id') id: string, 
    @Business() businessId: string | null,
    @CurrentUser() user: any,
  ) {
    // Validación: Moderador no puede eliminar su propio perfil
    if (user?.role === 'moderator' && user.id === id) {
      throw new ForbiddenException('No puedes eliminar tu propio perfil');
    }

    // Si es super_admin, puede eliminar cualquier empleado
    if (user?.role === 'super_admin') {
      // Para super_admin, necesitamos obtener el business_id del empleado
      const employee = await this.staffService.findOneForSuperAdmin(id);
      return this.staffService.remove(id, employee.business_id);
    }
    
    // Admin y moderator solo pueden eliminar empleados de su negocio
    if (!businessId) {
      throw new BadRequestException('Business ID is required');
    }
    
    // Verificar que el usuario pertenezca a ese negocio
    if (user.business_id !== businessId) {
      throw new ForbiddenException('No tienes permiso para eliminar empleados de otro negocio');
    }

    // Validación: Moderador no puede eliminar administradores
    if (user?.role === 'moderator') {
      const employee = await this.staffService.findOne(id, businessId);
      if (employee.role === 'admin') {
        throw new ForbiddenException('No puedes eliminar un administrador');
      }
    }
    
    return this.staffService.remove(id, businessId);
  }

  @Post(':id/services/:serviceId')
  async assignService(
    @Param('id') userId: string,
    @Param('serviceId') serviceId: string,
    @Business() businessId: string | null,
    @CurrentUser() user: any,
  ) {
    // Si es super_admin, puede asignar servicios a cualquier trabajador
    if (user?.role === 'super_admin') {
      const employee = await this.staffService.findOneForSuperAdmin(userId);
      return this.staffService.assignServiceToStaff(userId, serviceId, employee.business_id);
    }

    // Admin y moderator solo pueden asignar servicios a trabajadores de su negocio
    if (!businessId) {
      throw new BadRequestException('Business ID is required');
    }

    // Verificar que el usuario pertenezca a ese negocio
    if (user.business_id !== businessId) {
      throw new ForbiddenException('No tienes permiso para asignar servicios a trabajadores de otro negocio');
    }

    return this.staffService.assignServiceToStaff(userId, serviceId, businessId);
  }

  @Delete(':id/services/:serviceId')
  async unassignService(
    @Param('id') userId: string,
    @Param('serviceId') serviceId: string,
    @Business() businessId: string | null,
    @CurrentUser() user: any,
  ) {
    // Si es super_admin, puede desasignar servicios de cualquier trabajador
    if (user?.role === 'super_admin') {
      const employee = await this.staffService.findOneForSuperAdmin(userId);
      return this.staffService.unassignServiceFromStaff(userId, serviceId, employee.business_id);
    }

    // Admin y moderator solo pueden desasignar servicios de trabajadores de su negocio
    if (!businessId) {
      throw new BadRequestException('Business ID is required');
    }

    // Verificar que el usuario pertenezca a ese negocio
    if (user.business_id !== businessId) {
      throw new ForbiddenException('No tienes permiso para desasignar servicios de trabajadores de otro negocio');
    }

    return this.staffService.unassignServiceFromStaff(userId, serviceId, businessId);
  }

  @Get(':id/services')
  async getStaffServices(
    @Param('id') userId: string,
    @Business() businessId: string | null,
    @CurrentUser() user: any,
  ) {
    // Si es super_admin, puede ver servicios de cualquier trabajador
    if (user?.role === 'super_admin') {
      const employee = await this.staffService.findOneForSuperAdmin(userId);
      return this.staffService.getStaffServices(userId, employee.business_id);
    }

    // Admin y moderator solo pueden ver servicios de trabajadores de su negocio
    if (!businessId) {
      throw new BadRequestException('Business ID is required');
    }

    // Verificar que el usuario pertenezca a ese negocio
    if (user.business_id !== businessId) {
      throw new ForbiddenException('No tienes permiso para ver servicios de trabajadores de otro negocio');
    }

    return this.staffService.getStaffServices(userId, businessId);
  }
}


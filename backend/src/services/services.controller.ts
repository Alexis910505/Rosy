import {
  Controller,
  Get,
  Post,
  Body,
  Patch,
  Param,
  Delete,
  Query,
  UseGuards,
} from '@nestjs/common';
import { ServicesService } from './services.service';
import { CreateServiceDto } from './dto/create-service.dto';
import { UpdateServiceDto } from './dto/update-service.dto';
import { JwtAuthGuard } from '../common/guards/jwt-auth.guard';
import { Business } from '../common/decorators/business.decorator';
import { CurrentUser } from '../common/decorators/current-user.decorator';
import { Public } from '../common/decorators/public.decorator';

@Controller('services')
export class ServicesController {
  constructor(private readonly servicesService: ServicesService) {}

  @Get()
  async findAll(
    @Business() businessId: string | null,
    @CurrentUser() user: any,
    @Query('category') category?: string,
  ) {
    // Requerir autenticación para obtener servicios filtrados por agencia
    // El guard JwtAuthGuard se ejecuta globalmente
    console.log('GET /services - businessId:', businessId, 'user role:', user?.role);
    
    // Si es super_admin y no hay businessId, retornar todos los servicios de todas las agencias
    if (!businessId && user?.role === 'super_admin') {
      return this.servicesService.findAllForSuperAdmin(category);
    }
    
    if (!businessId) {
      // Si no hay businessId y no es super_admin, retornar array vacío
      return [];
    }
    return this.servicesService.findActive(businessId);
  }

  @Public()
  @Get('categories')
  async getCategories(
    @Business() businessId: string | null,
    @CurrentUser() user: any,
  ) {
    // Si es super_admin y no hay businessId, retornar todas las categorías de todas las agencias
    if (!businessId && user?.role === 'super_admin') {
      return this.servicesService.getCategoriesForSuperAdmin();
    }
    return this.servicesService.getCategories(businessId);
  }

  @Public()
  @Get(':id')
  async findOne(@Param('id') id: string, @Business() businessId: string | null) {
    return this.servicesService.findOne(id, businessId);
  }

  @UseGuards(JwtAuthGuard)
  @Post()
  async create(
    @Body() createServiceDto: CreateServiceDto,
    @Business() businessId: string | null,
  ) {
    return this.servicesService.create(createServiceDto, businessId);
  }

  @UseGuards(JwtAuthGuard)
  @Patch(':id')
  async update(
    @Param('id') id: string,
    @Body() updateServiceDto: UpdateServiceDto,
    @Business() businessId: string | null,
  ) {
    return this.servicesService.update(id, updateServiceDto, businessId);
  }

  @UseGuards(JwtAuthGuard)
  @Delete(':id')
  async remove(@Param('id') id: string, @Business() businessId: string | null) {
    return this.servicesService.remove(id, businessId);
  }
}


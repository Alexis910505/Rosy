import {
  Controller,
  Get,
  Post,
  Body,
  Patch,
  Param,
  Delete,
  UseGuards,
} from '@nestjs/common';
import { BusinessesService } from './businesses.service';
import { CreateBusinessDto } from './dto/create-business.dto';
import { UpdateBusinessDto } from './dto/update-business.dto';
import { JwtAuthGuard } from '../common/guards/jwt-auth.guard';
import { SuperAdminGuard } from '../common/guards/super-admin.guard';

@Controller('admin/businesses')
@UseGuards(JwtAuthGuard, SuperAdminGuard)
export class BusinessesController {
  constructor(private readonly businessesService: BusinessesService) {}

  @Post()
  async create(@Body() createBusinessDto: CreateBusinessDto) {
    return this.businessesService.create(createBusinessDto);
  }

  @Get()
  async findAll() {
    return this.businessesService.findAll();
  }

  @Get('check-code/:code')
  async checkCode(@Param('code') code: string) {
    return this.businessesService.checkCodeAvailability(code);
  }

  @Get(':id')
  async findOne(@Param('id') id: string) {
    return this.businessesService.findOne(id);
  }

  @Patch(':id')
  async update(
    @Param('id') id: string,
    @Body() updateBusinessDto: UpdateBusinessDto,
  ) {
    return this.businessesService.update(id, updateBusinessDto);
  }

  @Delete(':id')
  async remove(@Param('id') id: string) {
    return this.businessesService.remove(id);
  }

  // Gestión de Staff
  @Get(':id/staff')
  async getBusinessStaff(@Param('id') id: string) {
    return this.businessesService.getBusinessStaff(id);
  }

  @Post(':id/staff/:staffId')
  async assignStaffToBusiness(
    @Param('id') id: string,
    @Param('staffId') staffId: string,
  ) {
    return this.businessesService.assignStaffToBusiness(id, staffId);
  }

  @Delete(':id/staff/:staffId')
  async unassignStaffFromBusiness(
    @Param('id') id: string,
    @Param('staffId') staffId: string,
  ) {
    return this.businessesService.unassignStaffFromBusiness(id, staffId);
  }

  // Gestión de Servicios
  @Get(':id/services')
  async getBusinessServices(@Param('id') id: string) {
    return this.businessesService.getBusinessServices(id);
  }

  @Post(':id/services/:serviceId')
  async assignServiceToBusiness(
    @Param('id') id: string,
    @Param('serviceId') serviceId: string,
  ) {
    return this.businessesService.assignServiceToBusiness(id, serviceId);
  }

  @Delete(':id/services/:serviceId')
  async unassignServiceFromBusiness(
    @Param('id') id: string,
    @Param('serviceId') serviceId: string,
  ) {
    return this.businessesService.unassignServiceFromBusiness(id, serviceId);
  }

  // Obtener todos los recursos disponibles (para asignar)
  @Get('resources/all-staff')
  async getAllStaff() {
    return this.businessesService.getAllStaff();
  }

  @Get('resources/all-services')
  async getAllServices() {
    return this.businessesService.getAllServices();
  }
}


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
import { LocationsService } from './locations.service';
import { JwtAuthGuard } from '../common/guards/jwt-auth.guard';
import { Business } from '../common/decorators/business.decorator';
import { Public } from '../common/decorators/public.decorator';

@Controller('locations')
export class LocationsController {
  constructor(private readonly locationsService: LocationsService) {}

  @Public()
  @Get()
  async findAll(@Business() businessId: string) {
    return this.locationsService.findActive(businessId);
  }

  @Public()
  @Get(':id')
  async findOne(@Param('id') id: string, @Business() businessId: string) {
    return this.locationsService.findOne(id, businessId);
  }

  @UseGuards(JwtAuthGuard)
  @Post()
  async create(@Body() createDto: any, @Business() businessId: string) {
    return this.locationsService.create(createDto, businessId);
  }

  @UseGuards(JwtAuthGuard)
  @Patch(':id')
  async update(
    @Param('id') id: string,
    @Body() updateDto: any,
    @Business() businessId: string,
  ) {
    return this.locationsService.update(id, updateDto, businessId);
  }

  @UseGuards(JwtAuthGuard)
  @Delete(':id')
  async remove(@Param('id') id: string, @Business() businessId: string) {
    return this.locationsService.remove(id, businessId);
  }
}


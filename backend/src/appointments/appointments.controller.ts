import {
  Controller,
  Get,
  Post,
  Body,
  Patch,
  Param,
  Query,
  UseGuards,
  Delete,
} from '@nestjs/common';
import { AppointmentsService } from './appointments.service';
import { CreateAppointmentDto } from './dto/create-appointment.dto';
import { UpdateAppointmentStatusDto } from './dto/update-appointment-status.dto';
import { JwtAuthGuard } from '../common/guards/jwt-auth.guard';
import { CurrentUser } from '../common/decorators/current-user.decorator';
import { Business } from '../common/decorators/business.decorator';

@Controller('appointments')
@UseGuards(JwtAuthGuard)
export class AppointmentsController {
  constructor(private readonly appointmentsService: AppointmentsService) {}

  @Post()
  async create(
    @Body() createAppointmentDto: CreateAppointmentDto,
    @CurrentUser() user: any,
    @Business() businessId: string,
  ) {
    return this.appointmentsService.create(
      createAppointmentDto,
      user.id,
      businessId,
    );
  }

  @Get()
  async findAll(
    @Business() businessId: string,
    @CurrentUser() user: any,
    @Query('user_id') userId?: string,
    @Query('provider_user_id') providerUserId?: string,
  ) {
    return this.appointmentsService.findAll(
      businessId,
      userId,
      providerUserId,
      user?.role,
    );
  }

  @Get('calendar')
  async getCalendar(
    @Business() businessId: string,
    @Query('start_date') startDate: string,
    @Query('end_date') endDate: string,
    @Query('provider_user_id') providerUserId?: string,
  ) {
    return this.appointmentsService.getCalendar(
      businessId,
      startDate,
      endDate,
      providerUserId,
    );
  }

  @Get('debug/all')
  async debugAll(@Business() businessId: string) {
    return this.appointmentsService.debugAllAppointments(businessId);
  }

  @Delete(':id/cancel')
  async cancel(
    @Param('id') id: string,
    @Business() businessId: string,
    @CurrentUser() user?: any,
  ) {
    return this.appointmentsService.cancel(id, businessId, user?.id);
  }

  @Patch(':id/status')
  async updateStatus(
    @Param('id') id: string,
    @Body() updateStatusDto: UpdateAppointmentStatusDto,
    @Business() businessId: string,
  ) {
    return this.appointmentsService.updateStatus(
      id,
      updateStatusDto,
      businessId,
    );
  }

  @Get(':id')
  async findOne(@Param('id') id: string, @Business() businessId: string) {
    return this.appointmentsService.findOne(id, businessId);
  }
}


import { Controller, Get, Put, Param, Body, UseGuards } from '@nestjs/common';
import { WorkingHoursService } from './working-hours.service';
import { JwtAuthGuard } from '../common/guards/jwt-auth.guard';
import { Business } from '../common/decorators/business.decorator';

@Controller('staff/:userId/working-hours')
@UseGuards(JwtAuthGuard)
export class WorkingHoursController {
  constructor(private readonly workingHoursService: WorkingHoursService) {}

  @Get()
  async getByStaff(
    @Param('userId') userId: string,
    @Business() businessId: string,
  ) {
    return this.workingHoursService.getByStaff(userId, businessId);
  }

  @Put()
  async updateByStaff(
    @Param('userId') userId: string,
    @Body() workingHours: any[],
    @Business() businessId: string,
  ) {
    return this.workingHoursService.updateByStaff(
      userId,
      workingHours,
      businessId,
    );
  }
}


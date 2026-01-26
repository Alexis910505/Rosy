import { Controller, Get, Put, Body, UseGuards } from '@nestjs/common';
import { UsersService } from './users.service';
import { JwtAuthGuard } from '../common/guards/jwt-auth.guard';
import { CurrentUser } from '../common/decorators/current-user.decorator';
import { Business } from '../common/decorators/business.decorator';

@Controller('users')
@UseGuards(JwtAuthGuard)
export class UsersController {
  constructor(private readonly usersService: UsersService) {}

  @Get('me')
  async getMe(@CurrentUser() user: any, @Business() businessId: string) {
    return this.usersService.findOne(user.id, businessId);
  }

  @Put('me')
  async updateMe(
    @CurrentUser() user: any,
    @Body() updateData: any,
    @Business() businessId: string,
  ) {
    return this.usersService.update(user.id, updateData, businessId);
  }

  @Get('me/appointments')
  async getMyAppointments(@CurrentUser() user: any, @Business() businessId: string) {
    return this.usersService.getAppointments(user.id, businessId);
  }
}


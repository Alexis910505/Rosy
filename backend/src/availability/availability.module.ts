import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';
import { AvailabilityService } from './availability.service';
import { AvailabilityController } from './availability.controller';
import { Service } from '../entities/service.entity';
import { User } from '../entities/user.entity';
import { WorkingHours } from '../entities/working-hours.entity';
import { Appointment } from '../entities/appointment.entity';
import { TimeOff } from '../entities/time-off.entity';
import { StaffService } from '../entities/staff-service.entity';

@Module({
  imports: [
    TypeOrmModule.forFeature([
      Service,
      User,
      WorkingHours,
      Appointment,
      TimeOff,
      StaffService,
    ]),
  ],
  controllers: [AvailabilityController],
  providers: [AvailabilityService],
  exports: [AvailabilityService],
})
export class AvailabilityModule {}


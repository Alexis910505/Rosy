import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';
import { AppointmentsService } from './appointments.service';
import { AppointmentsController } from './appointments.controller';
import { Appointment } from '../entities/appointment.entity';
import { Service } from '../entities/service.entity';
import { User } from '../entities/user.entity';
import { AppointmentService } from '../entities/appointment-service.entity';
import { StaffService } from '../entities/staff-service.entity';

@Module({
  imports: [
    TypeOrmModule.forFeature([
      Appointment,
      Service,
      User,
      AppointmentService,
      StaffService,
    ]),
  ],
  controllers: [AppointmentsController],
  providers: [AppointmentsService],
  exports: [AppointmentsService],
})
export class AppointmentsModule {}


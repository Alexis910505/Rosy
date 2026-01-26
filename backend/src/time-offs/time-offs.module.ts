import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';
import { TimeOffsService } from './time-offs.service';
import { TimeOffsController } from './time-offs.controller';
import { TimeOff } from '../entities/time-off.entity';
import { User } from '../entities/user.entity';

@Module({
  imports: [TypeOrmModule.forFeature([TimeOff, User])],
  controllers: [TimeOffsController],
  providers: [TimeOffsService],
  exports: [TimeOffsService],
})
export class TimeOffsModule {}


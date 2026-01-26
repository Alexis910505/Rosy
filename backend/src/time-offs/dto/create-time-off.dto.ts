import {
  IsUUID,
  IsDateString,
  IsString,
  IsOptional,
  IsEnum,
} from 'class-validator';
import { TimeOffType } from '../../entities/time-off.entity';

export class CreateTimeOffDto {
  @IsUUID()
  user_id: string; // ID del empleado (User con role admin/moderator/employee)

  @IsDateString()
  start_date: string;

  @IsDateString()
  end_date: string;

  @IsString()
  @IsOptional()
  start_time?: string;

  @IsString()
  @IsOptional()
  end_time?: string;

  @IsString()
  @IsOptional()
  reason?: string;

  @IsEnum(TimeOffType)
  type: TimeOffType;
}


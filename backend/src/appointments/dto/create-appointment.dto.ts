import {
  IsUUID,
  IsDateString,
  IsString,
  IsArray,
  IsOptional,
  IsNumber,
  Min,
  ValidateIf,
} from 'class-validator';

export class CreateAppointmentDto {
  @IsUUID()
  provider_user_id: string; // ID del empleado que atiende (User con role admin/moderator/employee)

  @IsUUID()
  @IsOptional()
  user_id?: string; // ID del cliente (opcional, si no se proporciona se usa el userId del token)

  @IsUUID()
  @IsOptional()
  location_id?: string;

  @IsDateString()
  date: string; // YYYY-MM-DD

  @IsString()
  start_time: string; // HH:mm

  @ValidateIf((o) => o.time_off_type == null) // Solo validar si NO es un time-off
  @IsArray()
  @IsUUID(undefined, { each: true })
  @IsOptional()
  service_ids?: string[]; // Opcional para time-offs

  @IsString()
  @IsOptional()
  end_time?: string; // Para time-offs, se puede especificar end_time directamente

  @IsString()
  @IsOptional()
  time_off_type?: string; // 'vacation', 'break', 'unavailable' - solo para time-offs

  @IsString()
  @IsOptional()
  notes?: string;
}


import { IsEmail, IsString, MinLength, IsOptional, IsBoolean, IsUUID, IsEnum } from 'class-validator';
import { Type, Transform } from 'class-transformer';

export enum StaffRole {
  ADMIN = 'admin',
  MODERATOR = 'moderator',
  EMPLOYEE = 'employee',
}

export class CreateStaffDto {
  @IsEmail()
  email: string;

  @IsString()
  @IsOptional()
  phone?: string;

  @IsString()
  @MinLength(2)
  name: string;

  @IsString()
  @MinLength(6)
  password: string;

  @IsString()
  @IsOptional()
  photo_url?: string;

  @IsBoolean()
  @IsOptional()
  @Transform(({ value }) => {
    if (value === 'true' || value === true) return true;
    if (value === 'false' || value === false) return false;
    return value;
  })
  is_active?: boolean;

  @IsEnum(StaffRole)
  @IsOptional()
  role?: StaffRole;

  @IsUUID()
  @IsOptional()
  business_id?: string; // Para super_admin, puede especificar a qué agencia asignar
}


import { IsEmail, IsString, MinLength, IsOptional, IsBoolean } from 'class-validator';
import { Type } from 'class-transformer';

export class RegisterDto {
  @IsString()
  @IsOptional()
  business_code?: string; // Código de la agencia (opcional: si hay solo una agencia, se asigna automáticamente)

  @IsEmail()
  @IsOptional()
  email?: string;

  @IsString()
  @IsOptional()
  phone?: string;

  @IsString()
  @MinLength(2)
  name: string;

  @IsString()
  @MinLength(6)
  password: string;

  @IsBoolean()
  @IsOptional()
  @Type(() => Boolean)
  is_temporary?: boolean; // true si fue creado por un empleado, false si se registró en la app
}


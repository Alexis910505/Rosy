import { IsString, IsEmail, MinLength, IsOptional } from 'class-validator';

export class CreateCustomerDto {
  @IsString()
  @MinLength(2)
  name: string;

  @IsEmail()
  @IsOptional()
  email?: string;

  @IsString()
  @IsOptional()
  phone?: string;

  @IsString()
  @MinLength(6)
  password: string;
  // is_temporary se establece automáticamente: true si se crea desde backoffice, false si se registra desde app
}


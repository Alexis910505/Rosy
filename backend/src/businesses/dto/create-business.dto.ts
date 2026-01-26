import { IsEmail, IsString, MinLength, IsOptional, Matches } from 'class-validator';

export class CreateBusinessDto {
  @IsString()
  @MinLength(2)
  name: string;

  @IsEmail()
  email: string;

  @IsString()
  @Matches(/^[a-z0-9-]+$/, {
    message: 'Code must contain only lowercase letters, numbers, and hyphens',
  })
  code: string; // Código único amigable (ej: "maria-salon")

  @IsString()
  @IsOptional()
  phone?: string;

  @IsString()
  @IsOptional()
  address?: string;

  @IsString()
  @IsOptional()
  logo_url?: string;
}


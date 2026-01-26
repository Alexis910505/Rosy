import { IsEmail, IsString, MinLength, IsOptional, Matches } from 'class-validator';

export class UpdateBusinessDto {
  @IsString()
  @MinLength(2)
  @IsOptional()
  name?: string;

  @IsEmail()
  @IsOptional()
  email?: string;

  @IsString()
  @Matches(/^[a-z0-9-]+$/, {
    message: 'Code must contain only lowercase letters, numbers, and hyphens',
  })
  @IsOptional()
  code?: string;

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


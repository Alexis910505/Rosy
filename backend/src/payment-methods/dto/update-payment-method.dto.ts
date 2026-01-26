import { IsString, Matches, Length, IsOptional, IsBoolean } from 'class-validator';

export class UpdatePaymentMethodDto {
  @IsString()
  @IsOptional()
  @Matches(/^\d{2}\/\d{2}$/, {
    message: 'La fecha de expiración debe estar en formato MM/AA',
  })
  expiry?: string;

  @IsString()
  @IsOptional()
  cardHolderName?: string;

  @IsBoolean()
  @IsOptional()
  is_default?: boolean;

  @IsBoolean()
  @IsOptional()
  is_active?: boolean;
}


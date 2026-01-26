import { IsString, Matches, Length, IsNotEmpty, IsOptional, IsBoolean } from 'class-validator';

export class CreatePaymentMethodDto {
  @IsString()
  @IsNotEmpty()
  @Matches(/^\d{13,19}$/, {
    message: 'El número de tarjeta debe tener entre 13 y 19 dígitos',
  })
  cardNumber: string;

  @IsString()
  @IsNotEmpty()
  @Matches(/^\d{2}\/\d{2}$/, {
    message: 'La fecha de expiración debe estar en formato MM/AA',
  })
  expiry: string;

  @IsString()
  @IsNotEmpty()
  @Length(3, 4, {
    message: 'El CVV debe tener 3 o 4 dígitos',
  })
  cvv: string;

  @IsString()
  @IsNotEmpty()
  cardHolderName: string;

  @IsBoolean()
  @IsOptional()
  is_default?: boolean;
}


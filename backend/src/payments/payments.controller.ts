import { Controller, Post, Body, UseGuards } from '@nestjs/common';
import { JwtAuthGuard } from '../common/guards/jwt-auth.guard';
import { PaymentsService } from './payments.service';
import { ValidateCardDto } from './dto/validate-card.dto';

@Controller('payments')
@UseGuards(JwtAuthGuard)
export class PaymentsController {
  constructor(private readonly paymentsService: PaymentsService) {}

  @Post('validate-card')
  async validateCard(@Body() validateCardDto: ValidateCardDto) {
    return this.paymentsService.validateCard(validateCardDto);
  }
}


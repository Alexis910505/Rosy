import { Controller, Get, Query, UseGuards } from '@nestjs/common';
import { AvailabilityService } from './availability.service';
import { JwtAuthGuard } from '../common/guards/jwt-auth.guard';
import { Business } from '../common/decorators/business.decorator';
import { Public } from '../common/decorators/public.decorator';

@Controller('availability')
export class AvailabilityController {
  constructor(private readonly availabilityService: AvailabilityService) {}

  @Public()
  @Get()
  async getAvailability(
    @Query('date') date: string,
    @Query('service_id') serviceId: string,
    @Query('provider_user_id') providerUserId: string | undefined,
    @Business() businessId: string | null,
  ) {
    console.log(`[AvailabilityController] GET /availability - date: ${date}, serviceId: ${serviceId}, businessId: ${businessId || 'null'}, providerUserId: ${providerUserId || 'none'}`);
    
    // Si no hay businessId, el usuario no está autenticado o no tiene business_id
    if (!businessId) {
      console.log('[AvailabilityController] No businessId available - returning empty slots');
      return {
        date,
        service_id: serviceId,
        slots: [],
      };
    }
    
    return this.availabilityService.getAvailability(
      date,
      serviceId,
      businessId,
      providerUserId,
    );
  }
}


import {
  Controller,
  Get,
  Post,
  Body,
  Param,
  Delete,
  Query,
  UseGuards,
} from '@nestjs/common';
import { TimeOffsService } from './time-offs.service';
import { CreateTimeOffDto } from './dto/create-time-off.dto';
import { JwtAuthGuard } from '../common/guards/jwt-auth.guard';
import { Business } from '../common/decorators/business.decorator';

@Controller('time-offs')
@UseGuards(JwtAuthGuard)
export class TimeOffsController {
  constructor(private readonly timeOffsService: TimeOffsService) {}

  @Post()
  async create(
    @Body() createTimeOffDto: CreateTimeOffDto,
    @Business() businessId: string,
  ) {
    return this.timeOffsService.create(createTimeOffDto, businessId);
  }

  @Get()
  async findAll(
    @Business() businessId: string,
    @Query('staff_id') staffId?: string,
  ) {
    return this.timeOffsService.findAll(businessId, staffId);
  }

  @Get(':id')
  async findOne(@Param('id') id: string, @Business() businessId: string) {
    return this.timeOffsService.findOne(id, businessId);
  }

  @Delete(':id')
  async remove(@Param('id') id: string, @Business() businessId: string) {
    return this.timeOffsService.remove(id, businessId);
  }
}


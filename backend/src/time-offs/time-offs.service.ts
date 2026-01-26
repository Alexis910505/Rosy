import { Injectable, NotFoundException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository, In } from 'typeorm';
import { TimeOff } from '../entities/time-off.entity';
import { User } from '../entities/user.entity';
import { CreateTimeOffDto } from './dto/create-time-off.dto';

@Injectable()
export class TimeOffsService {
  constructor(
    @InjectRepository(TimeOff)
    private timeOffRepository: Repository<TimeOff>,
    @InjectRepository(User)
    private userRepository: Repository<User>,
  ) {}

  async create(createTimeOffDto: CreateTimeOffDto, businessId: string) {
    // Verificar que el usuario existe y es un empleado
    const user = await this.userRepository.findOne({
      where: { 
        id: createTimeOffDto.user_id, 
        business_id: businessId,
        role: In(['admin', 'moderator', 'employee']),
      },
    });

    if (!user) {
      throw new NotFoundException('Employee not found');
    }

    const timeOff = this.timeOffRepository.create({
      user_id: createTimeOffDto.user_id,
      business_id: businessId,
      start_date: new Date(createTimeOffDto.start_date),
      end_date: new Date(createTimeOffDto.end_date),
      start_time: createTimeOffDto.start_time,
      end_time: createTimeOffDto.end_time,
      reason: createTimeOffDto.reason,
      type: createTimeOffDto.type,
    });

    return this.timeOffRepository.save(timeOff);
  }

  async findAll(businessId: string, userId?: string) {
    const where: any = { business_id: businessId };
    if (userId) where.user_id = userId;

    return this.timeOffRepository.find({
      where,
      relations: ['user'],
      order: { start_date: 'DESC' },
    });
  }

  async findOne(id: string, businessId: string) {
    const timeOff = await this.timeOffRepository.findOne({
      where: { id, business_id: businessId },
      relations: ['user'],
    });

    if (!timeOff) {
      throw new NotFoundException('Time off not found');
    }

    return timeOff;
  }

  async remove(id: string, businessId: string) {
    const timeOff = await this.findOne(id, businessId);
    await this.timeOffRepository.remove(timeOff);
    return { message: 'Time off deleted successfully' };
  }
}


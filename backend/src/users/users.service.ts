import { Injectable, NotFoundException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { User } from '../entities/user.entity';

@Injectable()
export class UsersService {
  constructor(
    @InjectRepository(User)
    private userRepository: Repository<User>,
  ) {}

  async findOne(id: string, businessId: string) {
    const user = await this.userRepository.findOne({
      where: { id, business_id: businessId },
    });

    if (!user) {
      throw new NotFoundException('User not found');
    }

    const { password_hash, ...result } = user;
    return result;
  }

  async update(id: string, updateData: Partial<User>, businessId: string) {
    const user = await this.findOne(id, businessId);
    Object.assign(user, updateData);
    return this.userRepository.save(user);
  }

  async getAppointments(userId: string, businessId: string) {
    const user = await this.userRepository.findOne({
      where: { id: userId, business_id: businessId },
      relations: ['appointments', 'appointments.staff', 'appointments.appointment_services', 'appointments.appointment_services.service'],
    });

    if (!user) {
      throw new NotFoundException('User not found');
    }

    return user.appointments;
  }
}


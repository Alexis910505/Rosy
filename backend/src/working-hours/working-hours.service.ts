import { Injectable, NotFoundException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository, In } from 'typeorm';
import { WorkingHours } from '../entities/working-hours.entity';
import { User } from '../entities/user.entity';

interface WorkingHoursDto {
  day_of_week: number;
  start_time: string;
  end_time: string;
  is_active: boolean;
}

@Injectable()
export class WorkingHoursService {
  constructor(
    @InjectRepository(WorkingHours)
    private workingHoursRepository: Repository<WorkingHours>,
    @InjectRepository(User)
    private userRepository: Repository<User>,
  ) {}

  async getByStaff(userId: string, businessId: string) {
    // Verificar que el usuario existe y es un empleado
    const user = await this.userRepository.findOne({
      where: { 
        id: userId, 
        business_id: businessId,
        role: In(['admin', 'moderator', 'employee']),
      },
    });

    if (!user) {
      throw new NotFoundException('Employee not found');
    }

    return this.workingHoursRepository.find({
      where: { user_id: userId },
      order: { day_of_week: 'ASC' },
    });
  }

  async updateByStaff(
    userId: string,
    workingHours: WorkingHoursDto[],
    businessId: string,
  ) {
    // Verificar que el usuario existe y es un empleado
    const user = await this.userRepository.findOne({
      where: { 
        id: userId, 
        business_id: businessId,
        role: In(['admin', 'moderator', 'employee']),
      },
    });

    if (!user) {
      throw new NotFoundException('Employee not found');
    }

    // Eliminar horarios existentes
    await this.workingHoursRepository.delete({ user_id: userId });

    // Crear nuevos horarios
    const newWorkingHours = workingHours.map((wh) =>
      this.workingHoursRepository.create({
        ...wh,
        user_id: userId,
      }),
    );

    return this.workingHoursRepository.save(newWorkingHours);
  }
}


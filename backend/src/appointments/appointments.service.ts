import {
  Injectable,
  NotFoundException,
  ConflictException,
  BadRequestException,
  ForbiddenException,
} from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository, Between, In, Not } from 'typeorm';
import { Appointment, AppointmentStatus } from '../entities/appointment.entity';
import { Service } from '../entities/service.entity';
import { User } from '../entities/user.entity';
import { AppointmentService } from '../entities/appointment-service.entity';
import { StaffService } from '../entities/staff-service.entity';
import { CreateAppointmentDto } from './dto/create-appointment.dto';
import { UpdateAppointmentStatusDto } from './dto/update-appointment-status.dto';

@Injectable()
export class AppointmentsService {
  constructor(
    @InjectRepository(Appointment)
    private appointmentRepository: Repository<Appointment>,
    @InjectRepository(Service)
    private serviceRepository: Repository<Service>,
    @InjectRepository(User)
    private userRepository: Repository<User>,
    @InjectRepository(AppointmentService)
    private appointmentServiceRepository: Repository<AppointmentService>,
    @InjectRepository(StaffService)
    private staffServiceRepository: Repository<StaffService>,
  ) {}

  async create(
    createAppointmentDto: CreateAppointmentDto,
    userId: string,
    businessId: string,
  ) {
    const { provider_user_id, user_id, service_ids, date, start_time, end_time, location_id, notes, time_off_type } =
      createAppointmentDto;
    
    // Si es un time-off (time_off_type está presente), crear como appointment con estado especial
    if (time_off_type) {
      return this.createTimeOff(
        provider_user_id,
        date,
        start_time,
        end_time || start_time, // Si no hay end_time, usar start_time
        businessId,
        notes,
        time_off_type,
      );
    }
    
    // Validar que service_ids esté presente para citas normales
    if (!service_ids || service_ids.length === 0) {
      throw new BadRequestException('service_ids is required for appointments');
    }
    
    // Si se proporciona user_id en el DTO, usarlo (para que empleados puedan crear citas para clientes)
    // Si no, usar el userId del token (para que clientes creen sus propias citas)
    const customerUserId = user_id || userId;

    // Verificar que el usuario existe y es un empleado del business
    const provider = await this.userRepository.findOne({
      where: { 
        id: provider_user_id, 
        business_id: businessId,
        role: In(['admin', 'moderator', 'employee']),
      },
    });

    if (!provider) {
      throw new NotFoundException('Provider (employee) not found');
    }

    // Obtener servicios y calcular duración total y precio total
    const services = await this.serviceRepository.find({
      where: { id: In(service_ids), business_id: businessId },
    });

    if (services.length !== service_ids.length) {
      throw new NotFoundException('Some services not found');
    }

    // Verificar que el empleado atiende estos servicios
    const staffServices = await this.staffServiceRepository.find({
      where: {
        user_id: provider_user_id,
        service_id: In(service_ids),
      },
    });

    if (staffServices.length !== service_ids.length) {
      throw new ConflictException(
        'Provider does not provide all selected services',
      );
    }

    const totalDuration = services.reduce(
      (sum, service) => sum + service.duration_min,
      0,
    );
    const totalPrice = services.reduce(
      (sum, service) => sum + Number(service.price),
      0,
    );

    // Calcular end_time (renombrado para evitar conflicto con end_time del DTO)
    const [hours, minutes] = start_time.split(':').map(Number);
    const startDate = new Date(`${date}T${start_time}`);
    const endDate = new Date(startDate.getTime() + totalDuration * 60000);
    const calculatedEndTime = `${endDate.getHours().toString().padStart(2, '0')}:${endDate.getMinutes().toString().padStart(2, '0')}`;

    // Verificar disponibilidad (básico - se mejorará en AvailabilityModule)
    // Usar DATE() para normalizar la comparación y evitar problemas de zona horaria
    const dateOnly = date; // Ya viene en formato YYYY-MM-DD
    console.log(`[AppointmentsService] Checking availability for provider ${provider_user_id}, date: ${dateOnly}, start: ${start_time}, end: ${calculatedEndTime}`);
    
    // Primero, listar todas las citas del proveedor en esta fecha para debugging
    const allAppointmentsOnDate = await this.appointmentRepository
      .createQueryBuilder('appointment')
      .where('appointment.business_id = :businessId', { businessId: businessId })
      .andWhere('appointment.provider_user_id = :providerUserId', { providerUserId: provider_user_id })
      .andWhere('DATE(appointment.date) = DATE(:date)', { date: dateOnly })
      .getMany();
    
    console.log(`[AppointmentsService] Total appointments for provider ${provider_user_id} on ${dateOnly} in business ${businessId}: ${allAppointmentsOnDate.length}`);
    allAppointmentsOnDate.forEach(apt => {
      console.log(`  - Appointment ${apt.id}: ${apt.start_time} - ${apt.end_time}, status: ${apt.status}, business: ${apt.business_id}`);
    });
    
    // Verificar disponibilidad - asegurarse de incluir business_id para evitar falsos positivos
    const conflictingAppointment = await this.appointmentRepository
      .createQueryBuilder('appointment')
      .where('appointment.business_id = :businessId', { businessId: businessId })
      .andWhere('appointment.provider_user_id = :providerUserId', { providerUserId: provider_user_id })
      .andWhere('DATE(appointment.date) = DATE(:date)', { date: dateOnly })
      .andWhere('appointment.status != :status', { status: AppointmentStatus.CANCELLED })
      .andWhere(
        '(appointment.start_time < :endTime AND appointment.end_time > :startTime)',
        { startTime: start_time, endTime: calculatedEndTime },
      )
      .getOne();

    if (conflictingAppointment) {
      console.log(`[AppointmentsService] Conflict found: appointment ${conflictingAppointment.id}, date: ${conflictingAppointment.date}, start: ${conflictingAppointment.start_time}, end: ${conflictingAppointment.end_time}, status: ${conflictingAppointment.status}`);
      throw new ConflictException('Time slot is already booked');
    }
    
    console.log(`[AppointmentsService] No conflicts found, proceeding to create appointment`);

    // Crear cita
    // Si el horario está disponible, la cita se confirma automáticamente
    // Usar el string de fecha directamente - PostgreSQL manejará la conversión
    // Formato: YYYY-MM-DD
    const appointmentDate = date; // Ya viene en formato YYYY-MM-DD
    console.log(`[AppointmentsService] Creating appointment with date string: ${appointmentDate}`);
    
    const appointment = this.appointmentRepository.create({
      business_id: businessId,
      user_id: customerUserId,
      provider_user_id: provider_user_id,
      location_id,
      date: appointmentDate as any, // TypeORM convertirá el string a Date automáticamente
      start_time,
      end_time: calculatedEndTime,
      status: AppointmentStatus.CONFIRMED, // Confirmada automáticamente si el horario está disponible
      total_price: totalPrice,
      notes,
    });

    const savedAppointment = await this.appointmentRepository.save(appointment);

    // Crear relaciones con servicios
    const appointmentServices = services.map((service) =>
      this.appointmentServiceRepository.create({
        appointment_id: savedAppointment.id,
        service_id: service.id,
        price: Number(service.price),
        duration_minutes: service.duration_min,
      }),
    );

    await this.appointmentServiceRepository.save(appointmentServices);

    return this.findOne(savedAppointment.id, businessId);
  }

  // Crear un time-off como appointment
  private async createTimeOff(
    providerUserId: string,
    date: string,
    startTime: string,
    endTime: string,
    businessId: string,
    notes?: string,
    timeOffType: string = 'unavailable',
  ) {
    // Verificar que el usuario existe y es un empleado
    const provider = await this.userRepository.findOne({
      where: { 
        id: providerUserId, 
        business_id: businessId,
        role: In(['admin', 'moderator', 'employee']),
      },
    });

    if (!provider) {
      throw new NotFoundException('Employee not found');
    }

    // Convertir time_off_type a AppointmentStatus
    let status: AppointmentStatus;
    switch (timeOffType.toLowerCase()) {
      case 'vacation':
        status = AppointmentStatus.VACATION;
        break;
      case 'break':
        status = AppointmentStatus.BREAK;
        break;
      case 'unavailable':
      default:
        status = AppointmentStatus.UNAVAILABLE;
        break;
    }

    // Verificar disponibilidad (excluir time-offs también)
    const dateOnly = date;
    const conflictingAppointment = await this.appointmentRepository
      .createQueryBuilder('appointment')
      .where('appointment.business_id = :businessId', { businessId: businessId })
      .andWhere('appointment.provider_user_id = :providerUserId', { providerUserId: providerUserId })
      .andWhere('DATE(appointment.date) = DATE(:date)', { date: dateOnly })
      .andWhere('appointment.status != :status', { status: AppointmentStatus.CANCELLED })
      .andWhere(
        '(appointment.start_time < :endTime AND appointment.end_time > :startTime)',
        { startTime: startTime, endTime: endTime },
      )
      .getOne();

    if (conflictingAppointment) {
      throw new ConflictException('Time slot is already booked');
    }

    const appointment = this.appointmentRepository.create({
      business_id: businessId,
      user_id: null, // Time-off no tiene cliente
      provider_user_id: providerUserId,
      location_id: null,
      date: date as any,
      start_time: startTime,
      end_time: endTime,
      status: status,
      total_price: 0, // Time-off no tiene precio
      notes: notes || `Time-off: ${timeOffType}`,
    });

    const saved = await this.appointmentRepository.save(appointment);
    return this.findOne(saved.id, businessId);
  }

  async findAll(
    businessId: string,
    userId?: string,
    providerUserId?: string,
    userRole?: string,
  ) {
    const where: any = { business_id: businessId };
    if (userId) where.user_id = userId;
    if (providerUserId) where.provider_user_id = providerUserId;

    // Si el usuario es un cliente (customer), excluir citas canceladas
    if (userRole === 'customer') {
      where.status = Not(AppointmentStatus.CANCELLED);
    }

    return this.appointmentRepository.find({
      where,
      relations: [
        'user',
        'provider',
        'location',
        'appointment_services',
        'appointment_services.service',
      ],
      order: { date: 'DESC', start_time: 'DESC' },
    });
  }

  async findOne(id: string, businessId: string) {
    const appointment = await this.appointmentRepository.findOne({
      where: { id, business_id: businessId },
      relations: [
        'user',
        'provider',
        'location',
        'appointment_services',
        'appointment_services.service',
      ],
    });

    if (!appointment) {
      throw new NotFoundException('Appointment not found');
    }

    return appointment;
  }

  async updateStatus(
    id: string,
    updateStatusDto: UpdateAppointmentStatusDto,
    businessId: string,
  ) {
    const appointment = await this.findOne(id, businessId);
    appointment.status = updateStatusDto.status;
    return this.appointmentRepository.save(appointment);
  }

  async cancel(id: string, businessId: string, userId?: string) {
    const appointment = await this.findOne(id, businessId);

    if (userId) {
      // Para time-offs (user_id es null), verificar provider_user_id
      // Para citas normales, verificar user_id
      const isTimeOff = appointment.user_id === null;
      const canCancel = isTimeOff
        ? appointment.provider_user_id === userId
        : appointment.user_id === userId;

      if (!canCancel) {
        throw new ForbiddenException('You can only cancel your own appointments');
      }
    }

    appointment.status = AppointmentStatus.CANCELLED;
    return this.appointmentRepository.save(appointment);
  }

  async getCalendar(
    businessId: string,
    startDate: string,
    endDate: string,
    providerUserId?: string,
  ) {
    const where: any = {
      business_id: businessId,
      date: Between(new Date(startDate), new Date(endDate)),
    };

    if (providerUserId) {
      where.provider_user_id = providerUserId;
    }

    return this.appointmentRepository.find({
      where,
      relations: ['user', 'staff', 'appointment_services', 'appointment_services.service'],
      order: { date: 'ASC', start_time: 'ASC' },
    });
  }

  // Método de depuración para ver todas las citas
  async debugAllAppointments(businessId: string) {
    const appointments = await this.appointmentRepository.find({
      where: { business_id: businessId },
      order: { date: 'DESC', start_time: 'DESC' },
      take: 50, // Limitar a 50 para no sobrecargar
    });

    return {
      total: appointments.length,
      appointments: appointments.map(apt => ({
        id: apt.id,
        date: apt.date,
        start_time: apt.start_time,
        end_time: apt.end_time,
        status: apt.status,
        provider_user_id: apt.provider_user_id,
        user_id: apt.user_id,
        business_id: apt.business_id,
        created_at: apt.created_at,
      })),
    };
  }
}


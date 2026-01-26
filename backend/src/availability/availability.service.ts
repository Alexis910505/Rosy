import { Injectable, NotFoundException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository, Between, LessThanOrEqual, MoreThanOrEqual, Not, In } from 'typeorm';
import { Service } from '../entities/service.entity';
import { User } from '../entities/user.entity';
import { WorkingHours } from '../entities/working-hours.entity';
import { Appointment, AppointmentStatus } from '../entities/appointment.entity';
import { TimeOff } from '../entities/time-off.entity';
import { StaffService } from '../entities/staff-service.entity';

export interface AvailabilitySlot {
  start_time: string;
  end_time: string;
  provider_user_id: string;
  provider_name: string;
  available: boolean;
  reason?: string;
}

@Injectable()
export class AvailabilityService {
  constructor(
    @InjectRepository(Service)
    private serviceRepository: Repository<Service>,
    @InjectRepository(User)
    private userRepository: Repository<User>,
    @InjectRepository(WorkingHours)
    private workingHoursRepository: Repository<WorkingHours>,
    @InjectRepository(Appointment)
    private appointmentRepository: Repository<Appointment>,
    @InjectRepository(TimeOff)
    private timeOffRepository: Repository<TimeOff>,
    @InjectRepository(StaffService)
    private staffServiceRepository: Repository<StaffService>,
  ) {}

  async getAvailability(
    date: string,
    serviceId: string,
    businessId: string,
    providerUserId?: string,
  ) {
    console.log(`[Availability] Request - date: ${date}, serviceId: ${serviceId}, businessId: ${businessId}, providerUserId: ${providerUserId || 'none'}`);
    
    // Obtener servicio - primero buscar sin filtro de business_id para ver si existe
    let service = await this.serviceRepository.findOne({
      where: { id: serviceId },
    });

    if (!service) {
      console.log(`[Availability] Service ${serviceId} not found`);
      throw new NotFoundException('Service not found');
    }

    console.log(`[Availability] Service found: ${service.name}, business_id: ${service.business_id}, expected businessId: ${businessId}`);

    // Si el servicio tiene business_id, debe coincidir con el businessId del usuario
    // Si el servicio es global (business_id null), puede ser usado por cualquier business
    if (service.business_id && service.business_id !== businessId) {
      console.log(`[Availability] Service business_id (${service.business_id}) does not match user businessId (${businessId})`);
      throw new NotFoundException('Service not found for this business');
    }

    const targetDate = new Date(date);
    const dayOfWeek = targetDate.getDay(); // 0=Domingo, 1=Lunes, etc.

    // Obtener usuarios (empleados) que atienden este servicio
    let providerList: User[];
    if (providerUserId) {
      const provider = await this.userRepository.findOne({
        where: { 
          id: providerUserId, 
          business_id: businessId,
          role: In(['admin', 'moderator', 'employee']),
        },
        relations: ['staff_services'],
      });
      if (!provider) {
        console.log(`[Availability] Provider ${providerUserId} not found`);
        throw new NotFoundException('Provider (employee) not found');
      }
      // Verificar que el empleado atiende este servicio
      const canProvideService = provider.staff_services?.some(
        (ss) => ss.service_id === serviceId,
      );
      if (!canProvideService) {
        console.log(`[Availability] Provider ${providerUserId} does not provide service ${serviceId}`);
        throw new NotFoundException('Provider does not provide this service');
      }
      providerList = [provider];
      console.log(`[Availability] Provider ${providerUserId} found and can provide service`);
    } else {
      // Obtener todos los empleados que atienden este servicio
      console.log(`[Availability] Searching for employees with service ${serviceId} in business ${businessId}`);
      
      providerList = await this.userRepository
        .createQueryBuilder('user')
        .innerJoin('user.staff_services', 'ss')
        .where('user.business_id = :businessId', { businessId })
        .andWhere('user.is_active = true')
        .andWhere('user.role IN (:...roles)', { roles: ['admin', 'moderator', 'employee'] })
        .andWhere('ss.service_id = :serviceId', { serviceId })
        .getMany();
      
      console.log(`[Availability] Found ${providerList.length} employees for service ${serviceId}`);
      
      if (providerList.length === 0) {
        // Verificar si hay empleados en el business pero sin asignar a este servicio
        const totalEmployees = await this.userRepository.count({
          where: {
            business_id: businessId,
            is_active: true,
            role: In(['admin', 'moderator', 'employee']),
          },
        });
        console.log(`[Availability] No employees assigned to service ${serviceId}. Total employees in business: ${totalEmployees}`);
        
        // Verificar si hay asignaciones de este servicio en otros businesses
        const staffServiceCount = await this.staffServiceRepository.count({
          where: { service_id: serviceId },
        });
        console.log(`[Availability] Total staff_services records for service ${serviceId}: ${staffServiceCount}`);
      }
    }

    if (providerList.length === 0) {
      console.log(`[Availability] No providers found for service ${serviceId} - returning empty slots`);
      return {
        date,
        service_id: serviceId,
        slots: [],
      };
    }

    console.log(`[Availability] Found ${providerList.length} employees assigned to service ${serviceId}`);

    // Obtener la duración del servicio
    const serviceDuration = service.duration_min || 60; // Duración por defecto: 60 minutos

    // Generar horarios disponibles desde las 9 AM hasta las 4 PM (16:00)
    const allSlots: AvailabilitySlot[] = [];
    const startHour = 9; // 9 AM
    const endHour = 16; // 4 PM
    const slotInterval = 60; // Intervalo de 1 hora

    for (const provider of providerList) {
      // Obtener todas las citas del día para este empleado una sola vez (antes del bucle)
      // Normalizar la fecha a string YYYY-MM-DD para la comparación
      const dateStr = date; // Ya viene en formato YYYY-MM-DD
      
      const appointments = await this.appointmentRepository
        .createQueryBuilder('appointment')
        .where('appointment.provider_user_id = :providerId', { providerId: provider.id })
        .andWhere('DATE(appointment.date) = DATE(:date)', { date: dateStr })
        .andWhere('appointment.status != :cancelled', { cancelled: AppointmentStatus.CANCELLED })
        .getMany();

      console.log(`[Availability] Found ${appointments.length} appointments for provider ${provider.id} (${provider.name}) on ${dateStr}`);
      if (appointments.length > 0) {
        appointments.forEach(apt => {
          console.log(`[Availability] Appointment: ${apt.start_time}-${apt.end_time}, status: ${apt.status}, id: ${apt.id}`);
        });
      }

      // Obtener todos los bloqueos (time offs) del día para este empleado una sola vez
      const timeOffs = await this.timeOffRepository.find({
        where: {
          user_id: provider.id,
          start_date: LessThanOrEqual(targetDate),
          end_date: MoreThanOrEqual(targetDate),
        },
      });

      // Generar slots de 1 hora desde las 9 AM hasta las 4 PM (incluyendo el último turno a las 4 PM)
      let currentHour = startHour;
      let currentMin = 0;

      while (currentHour <= endHour) {
        const slotStart = `${currentHour.toString().padStart(2, '0')}:${currentMin.toString().padStart(2, '0')}`;
        
        // Calcular fin del slot basado en la duración del servicio
        const slotStartDate = new Date(`2000-01-01T${slotStart}`);
        const slotEndDate = new Date(slotStartDate.getTime() + serviceDuration * 60000);
        const slotEndHour = slotEndDate.getHours();
        const slotEndMin = slotEndDate.getMinutes();
        const slotEnd = `${slotEndHour.toString().padStart(2, '0')}:${slotEndMin.toString().padStart(2, '0')}`;

        // El último turno disponible empieza a las 4 PM (16:00)

        let isAvailable = true;
        let reason: string | undefined = undefined;

        // Verificar si el slot se solapa con alguna cita existente
        for (const appointment of appointments) {
          // Normalizar tiempos (remover segundos si existen, formato HH:mm)
          const aptStart = appointment.start_time.split(':').slice(0, 2).join(':');
          const aptEnd = appointment.end_time.split(':').slice(0, 2).join(':');
          
          // Convertir tiempos a minutos para comparación numérica
          const slotStartMinutes = this.timeToMinutes(slotStart);
          const slotEndMinutes = this.timeToMinutes(slotEnd);
          const aptStartMinutes = this.timeToMinutes(aptStart);
          const aptEndMinutes = this.timeToMinutes(aptEnd);
          
          // Verificar solapamiento: dos intervalos se solapan si:
          // - El inicio del slot está dentro del rango de la cita, O
          // - El fin del slot está dentro del rango de la cita, O
          // - El slot contiene completamente la cita
          if (
            (slotStartMinutes >= aptStartMinutes && slotStartMinutes < aptEndMinutes) ||
            (slotEndMinutes > aptStartMinutes && slotEndMinutes <= aptEndMinutes) ||
            (slotStartMinutes <= aptStartMinutes && slotEndMinutes >= aptEndMinutes)
          ) {
            isAvailable = false;
            reason = 'Ya hay una cita';
            console.log(`[Availability] Slot ${slotStart}-${slotEnd} overlaps with appointment ${aptStart}-${aptEnd}`);
            break;
          }
        }

        // Verificar bloqueos (time offs) solo si el slot aún está disponible
        if (isAvailable) {
          for (const timeOff of timeOffs) {
            if (!timeOff.start_time || !timeOff.end_time) {
              // Bloqueo completo del día
              isAvailable = false;
              reason = 'Día bloqueado';
              break;
            }
            // Normalizar tiempos del bloqueo
            const toStart = timeOff.start_time.split(':').slice(0, 2).join(':');
            const toEnd = timeOff.end_time.split(':').slice(0, 2).join(':');
            
            // Convertir tiempos a minutos para comparación numérica
            const slotStartMinutes = this.timeToMinutes(slotStart);
            const slotEndMinutes = this.timeToMinutes(slotEnd);
            const toStartMinutes = this.timeToMinutes(toStart);
            const toEndMinutes = this.timeToMinutes(toEnd);
            
            // Verificar si el slot se solapa con el bloqueo
            if (
              (slotStartMinutes >= toStartMinutes && slotStartMinutes < toEndMinutes) ||
              (slotEndMinutes > toStartMinutes && slotEndMinutes <= toEndMinutes) ||
              (slotStartMinutes <= toStartMinutes && slotEndMinutes >= toEndMinutes)
            ) {
              isAvailable = false;
              reason = 'Horario bloqueado';
              break;
            }
          }
        }

        allSlots.push({
          start_time: slotStart,
          end_time: slotEnd,
          provider_user_id: provider.id,
          provider_name: provider.name,
          available: isAvailable,
          reason: reason,
        });

        console.log(`[Availability] Slot generated: ${slotStart}-${slotEnd} for ${provider.name}, available: ${isAvailable}`);

        // Avanzar al siguiente slot (1 hora)
        currentHour++;
      }
      
      console.log(`[Availability] Generated ${allSlots.length} slots for employee ${provider.name} (${provider.id})`);
      console.log(`[Availability] Slot hours: ${allSlots.map(s => s.start_time).join(', ')}`);
    }

    return {
      date,
      service_id: serviceId,
      slots: allSlots,
    };
  }

  private generateSlots(
    startTime: string,
    endTime: string,
    durationMinutes: number,
    timeOffs: TimeOff[],
    appointments: Appointment[],
    staffId: string,
    staffName: string,
  ): AvailabilitySlot[] {
    const slots: AvailabilitySlot[] = [];
    const slotInterval = 60; // 1 hora

    const [startHour, startMin] = startTime.split(':').map(Number);
    const [endHour, endMin] = endTime.split(':').map(Number);

    let currentHour = startHour;
    let currentMin = 0; // Siempre empezar en :00 para rangos de 1 hora

    while (currentHour < endHour) {
      const slotStart = `${currentHour.toString().padStart(2, '0')}:${currentMin.toString().padStart(2, '0')}`;

      // Calcular fin del slot
      const slotStartDate = new Date(`2000-01-01T${slotStart}`);
      const slotEndDate = new Date(
        slotStartDate.getTime() + durationMinutes * 60000,
      );
      const slotEnd = `${slotEndDate.getHours().toString().padStart(2, '0')}:${slotEndDate.getMinutes().toString().padStart(2, '0')}`;

      // Verificar que el slot no se salga del horario de trabajo
      if (
        slotEndDate.getHours() > endHour ||
        (slotEndDate.getHours() === endHour &&
          slotEndDate.getMinutes() > endMin)
      ) {
        break;
      }

      // Verificar bloqueos
      const isBlocked = timeOffs.some((timeOff) => {
        if (!timeOff.start_time || !timeOff.end_time) {
          return true; // Bloqueo completo del día
        }
        return (
          slotStart >= timeOff.start_time && slotStart < timeOff.end_time
        );
      });

      // Verificar citas existentes
      const hasConflict = appointments.some((apt) => {
        return (
          (slotStart >= apt.start_time && slotStart < apt.end_time) ||
          (slotEnd > apt.start_time && slotEnd <= apt.end_time) ||
          (slotStart <= apt.start_time && slotEnd >= apt.end_time)
        );
      });

      slots.push({
        start_time: slotStart,
        end_time: slotEnd,
        provider_user_id: staffId,
        provider_name: staffName,
        available: !isBlocked && !hasConflict,
        reason: isBlocked
          ? 'Bloqueado'
          : hasConflict
            ? 'Ya hay una cita'
            : undefined,
      });

      // Avanzar al siguiente slot (1 hora)
      currentHour++;
    }

    return slots;
  }

  // Convertir tiempo en formato HH:mm a minutos desde medianoche
  private timeToMinutes(time: string): number {
    const parts = time.split(':');
    const hours = parseInt(parts[0], 10);
    const minutes = parts.length > 1 ? parseInt(parts[1], 10) : 0;
    return hours * 60 + minutes;
  }
}


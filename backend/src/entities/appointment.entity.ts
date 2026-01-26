import {
  Entity,
  PrimaryGeneratedColumn,
  Column,
  CreateDateColumn,
  UpdateDateColumn,
  ManyToOne,
  OneToMany,
  JoinColumn,
  Index,
} from 'typeorm';
import { Business } from './business.entity';
import { User } from './user.entity';
import { Location } from './location.entity';
import { AppointmentService } from './appointment-service.entity';

export enum AppointmentStatus {
  PENDING = 'pending',
  CONFIRMED = 'confirmed',
  COMPLETED = 'completed',
  CANCELLED = 'cancelled',
  // Estados de Time-Off (Tiempo Fuera)
  VACATION = 'vacation', // Vacaciones
  BREAK = 'break', // Descanso
  UNAVAILABLE = 'unavailable', // No Disponible
}

@Entity('appointments')
@Index('idx_appointments_business_date', ['business_id', 'date'])
@Index('idx_appointments_provider_date', ['provider_user_id', 'date'])
@Index('idx_appointments_user', ['user_id'])
export class Appointment {
  @PrimaryGeneratedColumn('uuid')
  id: string;

  @Column({ type: 'uuid' })
  @Index()
  business_id: string;

  @Column({ type: 'uuid', nullable: true })
  user_id: string;

  @Column({ type: 'uuid', nullable: true })
  provider_user_id: string; // Empleado que atiende (ahora es un User con role admin/moderator/employee)

  @Column({ type: 'uuid', nullable: true })
  location_id: string;

  @Column({ type: 'date' })
  date: Date;

  @Column({ type: 'time' })
  start_time: string;

  @Column({ type: 'time' })
  end_time: string;

  @Column({
    type: 'enum',
    enum: AppointmentStatus,
    default: AppointmentStatus.PENDING,
  })
  status: AppointmentStatus;

  @Column({ type: 'decimal', precision: 10, scale: 2 })
  total_price: number;

  @Column({ type: 'text', nullable: true })
  notes: string;

  @CreateDateColumn()
  created_at: Date;

  @UpdateDateColumn()
  updated_at: Date;

  // Relations
  @ManyToOne(() => Business, (business) => business.appointments)
  @JoinColumn({ name: 'business_id' })
  business: Business;

  @ManyToOne(() => User, (user) => user.appointments, { nullable: true })
  @JoinColumn({ name: 'user_id' })
  user: User;

  @ManyToOne(() => User, { nullable: true })
  @JoinColumn({ name: 'provider_user_id' })
  provider: User; // Empleado que atiende la cita

  @ManyToOne(() => Location, { nullable: true })
  @JoinColumn({ name: 'location_id' })
  location: Location;

  @OneToMany(() => AppointmentService, (appointmentService) => appointmentService.appointment)
  appointment_services: AppointmentService[];
}


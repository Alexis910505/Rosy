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
import { AppointmentService } from './appointment-service.entity';
import { StaffService } from './staff-service.entity';

@Entity('services')
@Index('idx_services_business', ['business_id'])
export class Service {
  @PrimaryGeneratedColumn('uuid')
  id: string;

  @Column({ type: 'uuid', nullable: true })
  @Index()
  business_id: string | null;

  @Column({ type: 'varchar', length: 255 })
  name: string;

  @Column({ type: 'text', nullable: true })
  description: string;

  @Column({ type: 'decimal', precision: 10, scale: 2 })
  price: number;

  @Column({ type: 'integer', name: 'duration_min' })
  duration_min: number; // Duración en minutos

  @Column({ type: 'varchar', length: 100, nullable: true })
  category: string; // uñas, pelo, cejas, etc.

  @Column({ type: 'text', nullable: true })
  image_url: string;

  @Column({ type: 'boolean', default: true })
  is_active: boolean;

  @CreateDateColumn()
  created_at: Date;

  @UpdateDateColumn()
  updated_at: Date;

  // Relations
  @ManyToOne(() => Business, (business) => business.services)
  @JoinColumn({ name: 'business_id' })
  business: Business;

  @OneToMany(() => AppointmentService, (appointmentService) => appointmentService.service)
  appointment_services: AppointmentService[];

  @OneToMany(() => StaffService, (staffService) => staffService.service)
  staff_services: StaffService[];
}


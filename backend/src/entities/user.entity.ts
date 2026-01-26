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
import { Appointment } from './appointment.entity';
import { Notification } from './notification.entity';
import { WorkingHours } from './working-hours.entity';
import { TimeOff } from './time-off.entity';
import { StaffService } from './staff-service.entity';
import { PaymentMethod } from './payment-method.entity';

@Entity('users')
@Index(['business_id', 'email'], { unique: true, where: 'business_id IS NOT NULL' })
@Index(['business_id', 'phone'], { unique: true, where: 'business_id IS NOT NULL' })
@Index(['email'], { unique: true, where: 'role = \'super_admin\'' })
export class User {
  @PrimaryGeneratedColumn('uuid')
  id: string;

  @Column({ type: 'uuid', nullable: true })
  @Index()
  business_id: string | null; // Nullable para super_admin

  @Column({ type: 'varchar', length: 255, nullable: true })
  email: string;

  @Column({ type: 'varchar', length: 50, nullable: true })
  phone: string;

  @Column({ type: 'varchar', length: 255 })
  name: string;

  @Column({ type: 'varchar', length: 255 })
  password_hash: string;

  @Column({ type: 'varchar', length: 50, default: 'customer' })
  role: string; // customer (cliente), super_admin, admin, moderator, employee

  @Column({ type: 'text', nullable: true })
  photo_url: string; // Para empleados (staff)

  @Column({ type: 'boolean', default: true })
  is_active: boolean;

  @Column({ type: 'boolean', default: false })
  is_temporary: boolean; // true si fue creado por un empleado, false si se registró en la app

  @CreateDateColumn()
  created_at: Date;

  @UpdateDateColumn()
  updated_at: Date;

  // Relations
  @ManyToOne(() => Business, (business) => business.users)
  @JoinColumn({ name: 'business_id' })
  business: Business;

  @OneToMany(() => Appointment, (appointment) => appointment.user)
  appointments: Appointment[];

  @OneToMany(() => Notification, (notification) => notification.user)
  notifications: Notification[];

  // Relaciones para empleados (roles: admin, moderator, employee)
  @OneToMany(() => Appointment, (appointment) => appointment.provider)
  provider_appointments: Appointment[]; // Citas donde este usuario es el proveedor/empleado

  @OneToMany(() => WorkingHours, (workingHours) => workingHours.user)
  working_hours: WorkingHours[];

  @OneToMany(() => TimeOff, (timeOff) => timeOff.user)
  time_offs: TimeOff[];

  @OneToMany(() => StaffService, (staffService) => staffService.user)
  staff_services: StaffService[];

  @OneToMany(() => PaymentMethod, (paymentMethod) => paymentMethod.user)
  payment_methods: PaymentMethod[];
}


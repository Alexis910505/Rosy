import {
  Entity,
  PrimaryGeneratedColumn,
  Column,
  CreateDateColumn,
  UpdateDateColumn,
  ManyToOne,
  JoinColumn,
  Index,
} from 'typeorm';
import { Business } from './business.entity';
import { User } from './user.entity';

export enum TimeOffType {
  VACATION = 'vacation',
  BREAK = 'break',
  UNAVAILABLE = 'unavailable',
}

@Entity('time_offs')
@Index('idx_time_offs_user_date', ['user_id', 'start_date', 'end_date'])
export class TimeOff {
  @PrimaryGeneratedColumn('uuid')
  id: string;

  @Column({ type: 'uuid' })
  @Index()
  business_id: string;

  @Column({ type: 'uuid' })
  @Index()
  user_id: string;

  @Column({ type: 'date' })
  start_date: Date;

  @Column({ type: 'date' })
  end_date: Date;

  @Column({ type: 'time', nullable: true })
  start_time: string; // Opcional: para bloqueos parciales del día

  @Column({ type: 'time', nullable: true })
  end_time: string; // Opcional: para bloqueos parciales del día

  @Column({ type: 'text', nullable: true })
  reason: string;

  @Column({
    type: 'enum',
    enum: TimeOffType,
  })
  type: TimeOffType;

  @CreateDateColumn()
  created_at: Date;

  @UpdateDateColumn()
  updated_at: Date;

  // Relations
  @ManyToOne(() => Business, (business) => business.time_offs)
  @JoinColumn({ name: 'business_id' })
  business: Business;

  @ManyToOne(() => User)
  @JoinColumn({ name: 'user_id' })
  user: User;
}


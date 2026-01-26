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
import { User } from './user.entity';

export enum PaymentMethodType {
  CARD = 'card',
}

@Entity('payment_methods')
@Index('idx_payment_methods_user', ['user_id'])
export class PaymentMethod {
  @PrimaryGeneratedColumn('uuid')
  id: string;

  @Column({ type: 'uuid' })
  @Index()
  user_id: string;

  @Column({
    type: 'enum',
    enum: PaymentMethodType,
    default: PaymentMethodType.CARD,
  })
  type: PaymentMethodType;

  @Column({ type: 'varchar', length: 4 })
  last4: string; // Últimos 4 dígitos de la tarjeta

  @Column({ type: 'varchar', length: 50 })
  card_type: string; // Visa, Mastercard, etc.

  @Column({ type: 'varchar', length: 5 })
  expiry: string; // MM/AA

  @Column({ type: 'varchar', length: 100 })
  card_holder_name: string;

  @Column({ type: 'boolean', default: true })
  is_default: boolean; // Si es el método de pago por defecto

  @Column({ type: 'boolean', default: true })
  is_active: boolean;

  @CreateDateColumn()
  created_at: Date;

  @UpdateDateColumn()
  updated_at: Date;

  // Relations
  @ManyToOne(() => User, (user) => user.payment_methods)
  @JoinColumn({ name: 'user_id' })
  user: User;
}


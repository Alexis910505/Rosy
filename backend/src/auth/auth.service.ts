import {
  Injectable,
  UnauthorizedException,
  ConflictException,
} from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository, In } from 'typeorm';
import * as bcrypt from 'bcrypt';
import { User } from '../entities/user.entity';
import { Business } from '../entities/business.entity';
import { RegisterDto } from './dto/register.dto';
import { LoginDto } from './dto/login.dto';
import { JwtPayload } from './strategies/jwt.strategy';

@Injectable()
export class AuthService {
  constructor(
    @InjectRepository(User)
    private userRepository: Repository<User>,
    @InjectRepository(Business)
    private businessRepository: Repository<Business>,
    private jwtService: JwtService,
  ) {}

  async getBusinessCount() {
    return this.businessRepository.count();
  }

  async getUserWithBusiness(userId: string) {
    const user = await this.userRepository.findOne({
      where: { id: userId },
      relations: ['business', 'staff_services', 'staff_services.service'],
      select: ['id', 'name', 'email', 'phone', 'role', 'business_id', 'is_active', 'created_at'],
    });

    if (!user) {
      throw new UnauthorizedException('User not found');
    }

    const result: any = {
      ...user,
      business: user.business ? {
        id: user.business.id,
        name: user.business.name,
        code: user.business.code,
        logo_url: user.business.logo_url,
        email: user.business.email,
        phone: user.business.phone,
      } : null,
    };

    // Si es empleado, incluir los servicios que puede realizar
    if (user.role === 'employee' && user.staff_services) {
      result.staff_services = user.staff_services.map((ss) => ({
        id: ss.service.id,
        name: ss.service.name,
        description: ss.service.description,
        price: ss.service.price,
        duration_min: ss.service.duration_min,
        category: ss.service.category,
        image_url: ss.service.image_url,
        is_active: ss.service.is_active,
      }));
    }

    return result;
  }

  async getAllBusinesses() {
    return this.businessRepository.find({
      select: ['id', 'name', 'code', 'email', 'phone', 'logo_url'],
      order: { name: 'ASC' },
    });
  }

  async register(registerDto: RegisterDto) {
    let business;
    
    if (registerDto.business_code) {
      // Si se proporciona código, buscar por código
      business = await this.businessRepository.findOne({
        where: { code: registerDto.business_code },
      });

      if (!business) {
        throw new ConflictException('Business not found');
      }
    } else {
      // Si no se proporciona código, verificar si hay solo una agencia
      const businessCount = await this.businessRepository.count();
      
      if (businessCount === 0) {
        throw new ConflictException('No businesses available');
      }
      
      if (businessCount === 1) {
        // Si hay solo una agencia, usarla automáticamente
        const businesses = await this.businessRepository.find({ take: 1 });
        business = businesses[0];
      } else {
        // Si hay más de una agencia, se requiere el código
        throw new ConflictException('Business code is required when multiple businesses exist');
      }
    }

    // Validar que siempre haya un business_id para usuarios registrados desde la app
    if (!business || !business.id) {
      throw new ConflictException('Business ID is required for registration');
    }

    const business_id = business.id;

    // Verificar que email o phone no existan en este business
    if (registerDto.email) {
      const existingUser = await this.userRepository.findOne({
        where: { business_id, email: registerDto.email },
      });
      if (existingUser) {
        throw new ConflictException('Email already registered');
      }
    }

    if (registerDto.phone) {
      const existingUser = await this.userRepository.findOne({
        where: { business_id, phone: registerDto.phone },
      });
      if (existingUser) {
        throw new ConflictException('Phone already registered');
      }
    }

    const password_hash = await bcrypt.hash(registerDto.password, 10);

    // Asegurar que business_id nunca sea null para usuarios registrados desde la app
    const user = this.userRepository.create({
      ...registerDto,
      business_id: business_id, // Siempre debe tener un valor, nunca null
      password_hash,
      role: 'customer', // Todos los usuarios que se registran desde la app son clientes
      is_temporary: registerDto.is_temporary ?? false, // false por defecto (registrado desde la app), true si lo crea un empleado
    });

    // Validación adicional antes de guardar
    if (!user.business_id) {
      throw new ConflictException('Business ID is required. Registration failed.');
    }

    await this.userRepository.save(user);

    return this.generateToken(user);
  }

  async login(loginDto: LoginDto) {
    const { email, phone, password } = loginDto;

    if (!email && !phone) {
      throw new UnauthorizedException('Email or phone is required');
    }

    // Limpiar y normalizar email/phone
    const cleanEmail = email?.trim().toLowerCase();
    const cleanPhone = phone?.trim();

    console.log('🔐 Login attempt:', { email: cleanEmail, phone: cleanPhone });

    // Buscar usuario por email o phone (sin business_id - se detecta automáticamente)
    // Para super_admin, buscar sin filtro de business_id
    // Usar LOWER para búsqueda case-insensitive en PostgreSQL
    let user: User | null = null;

    if (cleanEmail) {
      // Primero intentar búsqueda exacta (como funciona en el script de reset password)
      user = await this.userRepository.findOne({
        where: { email: cleanEmail },
      });
      
      console.log('🔐 User found by exact email:', user ? { id: user.id, email: user.email, role: user.role } : 'NOT FOUND');
      
      // Si no se encuentra, intentar búsqueda case-insensitive
      if (!user) {
        user = await this.userRepository
          .createQueryBuilder('user')
          .where('LOWER(TRIM(user.email)) = LOWER(:email)', { email: cleanEmail })
          .getOne();
        
        console.log('🔐 User found by case-insensitive email:', user ? { id: user.id, email: user.email, role: user.role } : 'NOT FOUND');
      }
    } else if (cleanPhone) {
      user = await this.userRepository.findOne({
        where: { phone: cleanPhone },
      });
      
      console.log('🔐 User found by phone:', user ? { id: user.id, phone: user.phone, role: user.role } : 'NOT FOUND');
    }

    if (!user) {
      console.log('❌ Login failed: User not found');
      throw new UnauthorizedException('Invalid credentials');
    }

    console.log('🔐 Password received length:', password.length);
    console.log('🔐 Password received (first 3 chars):', password.substring(0, 3));
    console.log('🔐 Password received (last 3 chars):', password.substring(password.length - 3));
    console.log('🔐 Password received (JSON):', JSON.stringify(password));
    console.log('🔐 Password hash in DB (first 20 chars):', user.password_hash.substring(0, 20));
    
    // Limpiar la contraseña: eliminar espacios al inicio y final, y caracteres de control
    const cleanPassword = password.trim().replace(/[\r\n\t\f\v]/g, '');
    console.log('🔐 Clean password length:', cleanPassword.length);
    console.log('🔐 Clean password (JSON):', JSON.stringify(cleanPassword));
    
    const isPasswordValid = await bcrypt.compare(cleanPassword, user.password_hash);
    console.log('🔐 Password validation (clean):', isPasswordValid ? 'VALID' : 'INVALID');

    if (!isPasswordValid) {
      // Verificar si el hash corresponde a "password123"
      const testHash = await bcrypt.hash('password123', 10);
      const testCompare = await bcrypt.compare('password123', user.password_hash);
      console.log('🔐 Test: password123 vs DB hash:', testCompare ? 'MATCH' : 'NO MATCH');
      
      console.log('❌ Login failed: Invalid password');
      throw new UnauthorizedException('Invalid credentials');
    }

    console.log('✅ Login successful:', { userId: user.id, email: user.email, role: user.role });
    return this.generateToken(user);
  }

  async createSuperAdmin(email: string, password: string, name: string) {
    // Verificar que no exista un super admin con ese email
    const existing = await this.userRepository.findOne({
      where: { email, role: 'super_admin' },
    });

    if (existing) {
      throw new ConflictException('Super admin with this email already exists');
    }

    const password_hash = await bcrypt.hash(password, 10);

    const superAdmin = this.userRepository.create({
      email,
      password_hash,
      name,
      role: 'super_admin',
      business_id: null, // Super admin no tiene business_id
      is_active: true,
    });

    await this.userRepository.save(superAdmin);

    return {
      id: superAdmin.id,
      email: superAdmin.email,
      name: superAdmin.name,
      role: superAdmin.role,
    };
  }

  async validateUser(email: string, password: string): Promise<any> {
    const user = await this.userRepository.findOne({
      where: { email },
    });

    if (user && (await bcrypt.compare(password, user.password_hash))) {
      const { password_hash, ...result } = user;
      return result;
    }

    return null;
  }

  async findBusinessByCode(code: string) {
    const business = await this.businessRepository.findOne({
      where: { code },
      select: ['id', 'name', 'code', 'email', 'phone', 'logo_url'],
    });

    if (!business) {
      throw new ConflictException('Business not found');
    }

    return business;
  }

  async loginStaff(email: string, password: string, businessCode?: string) {
    // Buscar usuario con roles de empleado (admin, moderator, employee)
    let user: User | null = null;
    
    if (businessCode) {
      // Buscar business por código
      const business = await this.businessRepository.findOne({
        where: { code: businessCode },
      });

      if (!business) {
        throw new UnauthorizedException('Business not found');
      }

      // Buscar usuario con rol de empleado en esa agencia
      user = await this.userRepository.findOne({
        where: { 
          email, 
          business_id: business.id,
          role: In(['admin', 'moderator', 'employee']),
        },
        relations: ['business'],
      });
    } else {
      // Buscar usuario por email con rol de empleado (detecta automáticamente la agencia)
      user = await this.userRepository.findOne({
        where: { 
          email,
          role: In(['admin', 'moderator', 'employee']),
        },
        relations: ['business'],
      });
    }
    
    // Verificar que el usuario tenga business_id (empleados siempre deben tenerlo)
    if (user && !user.business_id) {
      throw new UnauthorizedException('Staff member is not associated with a business');
    }

    if (!user) {
      throw new UnauthorizedException('Invalid credentials');
    }

    const isPasswordValid = await bcrypt.compare(password, user.password_hash);

    if (!isPasswordValid) {
      throw new UnauthorizedException('Invalid credentials');
    }

    return this.generateStaffToken(user);
  }

  private generateToken(user: User) {
    // Validar que customer siempre tenga business_id
    if (user.role === 'customer' && !user.business_id) {
      throw new ConflictException('Customer must have business_id');
    }

    const payload: JwtPayload = {
      sub: user.id,
      email: user.email || user.phone,
      business_id: user.business_id, // Debe estar presente para customer
      role: user.role,
    };

    // Validación adicional del payload
    if (user.role === 'customer' && !payload.business_id) {
      throw new ConflictException('Cannot generate token: customer must have business_id');
    }

    return {
      access_token: this.jwtService.sign(payload),
      user: {
        id: user.id,
        email: user.email,
        phone: user.phone,
        name: user.name,
        role: user.role,
        business_id: user.business_id,
      },
    };
  }

  private generateStaffToken(user: User) {
    const payload: JwtPayload = {
      sub: user.id,
      email: user.email || user.phone,
      business_id: user.business_id,
      role: user.role, // admin, moderator, employee
    };

    return {
      access_token: this.jwtService.sign(payload),
      staff: {
        id: user.id,
        email: user.email,
        phone: user.phone,
        name: user.name,
        business_id: user.business_id,
        role: user.role,
        photo_url: user.photo_url,
      },
    };
  }
}


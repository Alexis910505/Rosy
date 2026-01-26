import { Injectable, UnauthorizedException } from '@nestjs/common';
import { PassportStrategy } from '@nestjs/passport';
import { ExtractJwt, Strategy } from 'passport-jwt';
import { ConfigService } from '@nestjs/config';

export interface JwtPayload {
  sub: string;
  email: string;
  business_id?: string | null; // Opcional para super_admin
  role: string;
}

@Injectable()
export class JwtStrategy extends PassportStrategy(Strategy) {
  constructor(private configService: ConfigService) {
    super({
      jwtFromRequest: ExtractJwt.fromAuthHeaderAsBearerToken(),
      ignoreExpiration: false,
      secretOrKey: configService.get<string>('JWT_SECRET') || 'your-secret-key',
    });
  }

  async validate(payload: JwtPayload) {
    // Super admin puede no tener business_id
    // Staff (admin, moderator, employee) y customer SIEMPRE deben tener business_id
    if (payload.role !== 'super_admin' && !payload.business_id) {
      throw new UnauthorizedException('Invalid token: missing business_id. Users registered from the app must always have a business_id.');
    }
    
    // Validación adicional: customer siempre debe tener business_id
    if (payload.role === 'customer' && !payload.business_id) {
      throw new UnauthorizedException('Invalid token: customer must have business_id');
    }
    
    return {
      id: payload.sub,
      email: payload.email,
      business_id: payload.business_id || null,
      role: payload.role, // Puede ser: super_admin, admin, moderator, employee, customer (cliente)
    };
  }
}


import { Injectable, ExecutionContext } from '@nestjs/common';
import { AuthGuard } from '@nestjs/passport';
import { Reflector } from '@nestjs/core';
import { Observable } from 'rxjs';

@Injectable()
export class JwtAuthGuard extends AuthGuard('jwt') {
  constructor(private reflector: Reflector) {
    super();
  }

  async canActivate(context: ExecutionContext): Promise<boolean> {
    const isPublic = this.reflector.getAllAndOverride<boolean>('isPublic', [
      context.getHandler(),
      context.getClass(),
    ]);

    if (isPublic) {
      // Para rutas públicas, intentar validar el token si está presente
      // pero no fallar si no está presente
      const request = context.switchToHttp().getRequest();
      const token = this.extractTokenFromHeader(request);
      
      if (token) {
        // Si hay token, intentar validarlo (pero no fallar si es inválido)
        // Esto permite que el decorador @Business() obtenga el business_id del usuario autenticado
        console.log('Public route with token, attempting validation');
        try {
          const result = await super.canActivate(context);
          return result as boolean;
        } catch (error) {
          // Si hay error al validar el token, permitir acceso pero sin usuario
          console.log('Public route - token validation failed:', error);
          return true;
        }
      }
      
      console.log('Public route without token');
      return true;
    }

    return super.canActivate(context) as Promise<boolean>;
  }

  handleRequest(err: any, user: any, info: any, context: ExecutionContext) {
    // Para rutas públicas, si hay error pero hay token, simplemente retornar sin usuario
    // Esto permite que la ruta sea accesible sin autenticación, pero si hay token válido,
    // el usuario estará disponible en request.user
    const isPublic = this.reflector.getAllAndOverride<boolean>('isPublic', [
      context.getHandler(),
      context.getClass(),
    ]);

    if (isPublic) {
      // Si es pública, retornar el usuario si está disponible, o null si hay error
      // Esto permite que la ruta funcione sin autenticación, pero use el usuario si está disponible
      if (err || !user) {
        console.log('Public route - no user available:', err?.message || 'no user');
        return null;
      }
      console.log('Public route - user authenticated:', { id: user.id, business_id: user.business_id, role: user.role });
      return user;
    }

    // Para rutas protegidas, usar el comportamiento normal
    if (err || !user) {
      throw err || new Error('Unauthorized');
    }
    return user;
  }

  private extractTokenFromHeader(request: any): string | undefined {
    const [type, token] = request.headers.authorization?.split(' ') ?? [];
    return type === 'Bearer' ? token : undefined;
  }
}


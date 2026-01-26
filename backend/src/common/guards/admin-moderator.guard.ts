import { Injectable, CanActivate, ExecutionContext, ForbiddenException } from '@nestjs/common';
import { Observable } from 'rxjs';

/**
 * Guard que permite acceso solo a usuarios con roles:
 * - super_admin: acceso total
 * - admin: puede gestionar empleados de su negocio
 * - moderator: puede gestionar empleados de su negocio
 * 
 * NO permite acceso a:
 * - employee: no puede gestionar empleados
 * - customer: no puede gestionar empleados
 */
@Injectable()
export class AdminModeratorGuard implements CanActivate {
  canActivate(
    context: ExecutionContext,
  ): boolean | Promise<boolean> | Observable<boolean> {
    const request = context.switchToHttp().getRequest();
    const user = request.user; // User object from JwtStrategy

    if (!user) {
      throw new ForbiddenException('User not authenticated');
    }

    const allowedRoles = ['super_admin', 'admin', 'moderator'];
    
    if (!allowedRoles.includes(user.role)) {
      throw new ForbiddenException('Solo administradores y moderadores pueden gestionar empleados');
    }

    return true;
  }
}


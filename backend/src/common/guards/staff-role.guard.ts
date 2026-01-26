import { Injectable, CanActivate, ExecutionContext, ForbiddenException } from '@nestjs/common';
import { Observable } from 'rxjs';

@Injectable()
export class StaffRoleGuard implements CanActivate {
  canActivate(
    context: ExecutionContext,
  ): boolean | Promise<boolean> | Observable<boolean> {
    const request = context.switchToHttp().getRequest();
    const user = request.user; // User object from JwtStrategy

    if (!user) {
      throw new ForbiddenException('Usuario no autenticado');
    }

    // Super admin siempre puede acceder
    if (user.role === 'super_admin') {
      return true;
    }

    // Solo admin y moderator pueden acceder al backoffice
    // employee no puede acceder
    const allowedRoles = ['admin', 'moderator'];
    
    if (!allowedRoles.includes(user.role)) {
      throw new ForbiddenException('No tienes permisos para acceder a esta sección. Solo administradores y moderadores pueden acceder.');
    }

    return true;
  }
}


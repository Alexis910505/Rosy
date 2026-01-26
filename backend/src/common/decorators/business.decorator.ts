import { createParamDecorator, ExecutionContext } from '@nestjs/common';

export const Business = createParamDecorator(
  (data: unknown, ctx: ExecutionContext): string | null => {
    const request = ctx.switchToHttp().getRequest();
    const user = request.user;
    
    // Si no hay usuario autenticado, retornar null (para rutas públicas)
    if (!user) {
      console.log('Business decorator - no user');
      return null;
    }
    
    // Super admin puede no tener business_id
    if (user.role === 'super_admin') {
      console.log('Business decorator - super_admin, returning null');
      return null;
    }
    
    // Para usuarios normales y staff, retornar business_id
    console.log('Business decorator - user:', { id: user.id, business_id: user.business_id, role: user.role });
    return user.business_id || null;
  },
);


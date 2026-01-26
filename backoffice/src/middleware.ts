import { NextResponse } from 'next/server'
import type { NextRequest } from 'next/server'

export function middleware(request: NextRequest) {
  // Permitir acceso a login sin autenticación
  if (request.nextUrl.pathname.startsWith('/login')) {
    return NextResponse.next()
  }

  // Para otras rutas, la verificación se hace en el cliente
  return NextResponse.next()
}

export const config = {
  matcher: ['/((?!api|_next/static|_next/image|favicon.ico).*)'],
}


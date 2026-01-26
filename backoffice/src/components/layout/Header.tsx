'use client'

import { useAuthStore } from '@/store/authStore'

export default function Header() {
  const { role } = useAuthStore()

  const getRoleLabel = (role: string | null) => {
    switch (role) {
      case 'super_admin':
        return 'Super Administrador'
      case 'admin':
        return 'Administrador'
      case 'moderator':
        return 'Moderador'
      case 'employee':
        return 'Empleado'
      case 'customer':
        return 'Cliente'
      default:
        return 'Usuario'
    }
  }

  return (
    <header className="bg-white shadow-sm border-b border-gray-200">
      <div className="px-6 py-4">
        <div className="flex items-center justify-between">
          <h2 className="text-xl font-semibold text-gray-900">
            {new Date().toLocaleDateString('es-ES', {
              weekday: 'long',
              year: 'numeric',
              month: 'long',
              day: 'numeric',
            })}
          </h2>
          <div className="flex items-center space-x-4">
            <span className="text-sm text-gray-600">{getRoleLabel(role)}</span>
          </div>
        </div>
      </div>
    </header>
  )
}


'use client'

import Link from 'next/link'
import { usePathname } from 'next/navigation'
import { useAuthStore } from '@/store/authStore'

const navigation = [
  { name: 'Dashboard', href: '/dashboard', icon: '📊' },
  { name: 'Servicios', href: '/dashboard/services', icon: '💅' },
  { name: 'Empleados', href: '/dashboard/staff', icon: '👥' },
  { name: 'Clientes', href: '/dashboard/customers', icon: '👤' },
  { name: 'Agenda', href: '/dashboard/appointments', icon: '📅' },
  { name: 'Horarios', href: '/dashboard/working-hours', icon: '🕐' },
  { name: 'Bloqueos', href: '/dashboard/time-offs', icon: '🚫' },
]

const superAdminNavigation = [
  { name: 'Agencias', href: '/dashboard/businesses', icon: '🏢' },
  { name: 'Recursos', href: '/dashboard/businesses/resources', icon: '🔧' },
]

export default function Sidebar() {
  const pathname = usePathname()
  const { logout, isSuperAdmin, isAdmin, isModerator } = useAuthStore()
  const isSuperAdminUser = isSuperAdmin()
  const isAdminUser = isAdmin()
  const isModeratorUser = isModerator()

  return (
    <div className="w-64 bg-gray-800 text-white flex flex-col">
      <div className="p-6">
        <h1 className="text-2xl font-bold text-pink-400">BeautyStyle</h1>
        <p className="text-sm text-gray-400 mt-1">
          {isSuperAdminUser ? 'Super Administración' : 'Panel de Administración'}
        </p>
      </div>

      <nav className="flex-1 px-4 py-6 space-y-2">
        {navigation.map((item) => {
          const isActive = pathname === item.href
          return (
            <Link
              key={item.name}
              href={item.href}
              className={`flex items-center px-4 py-2 rounded-lg transition-colors ${
                isActive
                  ? 'bg-pink-600 text-white'
                  : 'text-gray-300 hover:bg-gray-700 hover:text-white'
              }`}
            >
              <span className="mr-3 text-xl">{item.icon}</span>
              {item.name}
            </Link>
          )
        })}
        {isSuperAdminUser && (
          <>
            <div className="border-t border-gray-700 my-4"></div>
            {superAdminNavigation.filter(item => item.name === 'Agencias').map((item) => {
              const isActive = pathname === item.href
              return (
                <Link
                  key={item.name}
                  href={item.href}
                  className={`flex items-center px-4 py-2 rounded-lg transition-colors ${
                    isActive
                      ? 'bg-purple-600 text-white'
                      : 'text-gray-300 hover:bg-gray-700 hover:text-white'
                  }`}
                >
                  <span className="mr-3 text-xl">{item.icon}</span>
                  {item.name}
                </Link>
              )
            })}
          </>
        )}
        {(isSuperAdminUser || isAdminUser || isModeratorUser) && (
          <>
            {!isSuperAdminUser && <div className="border-t border-gray-700 my-4"></div>}
            {superAdminNavigation.filter(item => item.name === 'Recursos').map((item) => {
              const isActive = pathname === item.href
              return (
                <Link
                  key={item.name}
                  href={item.href}
                  className={`flex items-center px-4 py-2 rounded-lg transition-colors ${
                    isActive
                      ? 'bg-purple-600 text-white'
                      : 'text-gray-300 hover:bg-gray-700 hover:text-white'
                  }`}
                >
                  <span className="mr-3 text-xl">{item.icon}</span>
                  {item.name}
                </Link>
              )
            })}
          </>
        )}
      </nav>

      <div className="p-4 border-t border-gray-700">
        <button
          onClick={logout}
          className="w-full flex items-center px-4 py-2 text-gray-300 hover:bg-gray-700 hover:text-white rounded-lg transition-colors"
        >
          <span className="mr-3">🚪</span>
          Cerrar Sesión
        </button>
      </div>
    </div>
  )
}


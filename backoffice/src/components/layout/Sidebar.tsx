'use client'

import { useTranslations } from 'next-intl'
import { Link, usePathname } from '@/i18n/routing'
import { useAuthStore } from '@/store/authStore'

export default function Sidebar() {
  const t = useTranslations()
  const pathname = usePathname()
  const { logout, isSuperAdmin, isAdmin, isModerator } = useAuthStore()
  const isSuperAdminUser = isSuperAdmin()
  const isAdminUser = isAdmin()
  const isModeratorUser = isModerator()

  const navigation = [
    { name: t('dashboard.title'), href: '/dashboard', icon: '📊' },
    { name: t('dashboard.services'), href: '/dashboard/services', icon: '💅' },
    { name: t('dashboard.staff'), href: '/dashboard/staff', icon: '👥' },
    { name: t('dashboard.customers'), href: '/dashboard/customers', icon: '👤' },
    { name: t('appointments.title'), href: '/dashboard/appointments', icon: '📅' },
    { name: t('dashboard.workingHours'), href: '/dashboard/working-hours', icon: '🕐' },
    { name: t('dashboard.timeOffs'), href: '/dashboard/time-offs', icon: '🚫' },
  ]

  const superAdminNavigation = [
    { name: t('dashboard.businesses'), href: '/dashboard/businesses', icon: '🏢' },
    { name: t('common.resources'), href: '/dashboard/businesses/resources', icon: '🔧' },
  ]

  return (
    <div className="w-64 bg-gray-800 text-white flex flex-col">
      <div className="p-6">
        <h1 className="text-2xl font-bold text-pink-400">BeautyStyle</h1>
        <p className="text-sm text-gray-400 mt-1">
          {isSuperAdminUser ? t('roles.superAdmin') : t('auth.adminPanel')}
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
            {superAdminNavigation.filter(item => item.href === '/dashboard/businesses').map((item) => {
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
            {superAdminNavigation.filter(item => item.href === '/dashboard/businesses/resources').map((item) => {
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
          {t('common.logout')}
        </button>
      </div>
    </div>
  )
}


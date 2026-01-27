'use client'

import { useTranslations, useLocale } from 'next-intl'
import { useAuthStore } from '@/store/authStore'
import LanguageSelector from '@/components/LanguageSelector'

export default function Header() {
  const t = useTranslations()
  const locale = useLocale()
  const { role } = useAuthStore()

  const getRoleLabel = (role: string | null) => {
    switch (role) {
      case 'super_admin':
        return t('roles.superAdmin')
      case 'admin':
        return t('roles.admin')
      case 'moderator':
        return t('roles.moderator')
      case 'employee':
        return t('roles.employee')
      case 'customer':
        return t('roles.customer')
      default:
        return t('roles.user')
    }
  }

  return (
    <header className="bg-white shadow-sm border-b border-gray-200">
      <div className="px-6 py-4">
        <div className="flex items-center justify-between">
          <h2 className="text-xl font-semibold text-gray-900">
            {new Date().toLocaleDateString(locale === 'es' ? 'es-ES' : 'en-US', {
              weekday: 'long',
              year: 'numeric',
              month: 'long',
              day: 'numeric',
            })}
          </h2>
          <div className="flex items-center space-x-4">
            <LanguageSelector />
            <span className="text-sm text-gray-600">{getRoleLabel(role)}</span>
          </div>
        </div>
      </div>
    </header>
  )
}


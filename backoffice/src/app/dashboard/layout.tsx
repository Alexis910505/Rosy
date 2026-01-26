'use client'

import { useEffect, useState } from 'react'
import { useRouter } from 'next/navigation'
import { useAuthStore } from '@/store/authStore'
import Sidebar from '@/components/layout/Sidebar'
import Header from '@/components/layout/Header'

export default function DashboardLayout({
  children,
}: {
  children: React.ReactNode
}) {
  const router = useRouter()
  const { isAuthenticated, canAccessBackoffice, logout } = useAuthStore()
  const [mounted, setMounted] = useState(false)

  useEffect(() => {
    setMounted(true)
  }, [])

  useEffect(() => {
    if (mounted) {
      const role = useAuthStore.getState().role
      console.log('DashboardLayout - Current role:', role)
      console.log('DashboardLayout - isAuthenticated:', isAuthenticated)
      console.log('DashboardLayout - canAccessBackoffice:', canAccessBackoffice())
      
      if (!isAuthenticated) {
        router.push('/login')
      } else if (!canAccessBackoffice()) {
        // Si el usuario es employee, no puede acceder
        console.log('Access denied - role:', role)
        logout()
        router.push('/login')
        alert('No tienes permisos para acceder al panel de administración. Solo administradores y moderadores pueden acceder.')
      }
    }
  }, [mounted, isAuthenticated, canAccessBackoffice, router, logout])

  // Evitar error de hidratación: no renderizar hasta que el componente esté montado
  if (!mounted) {
    return (
      <div className="flex h-screen bg-gray-100">
        <div className="flex-1 flex items-center justify-center">
          <div className="animate-spin rounded-full h-12 w-12 border-b-2 border-pink-600"></div>
        </div>
      </div>
    )
  }

  if (!isAuthenticated || !canAccessBackoffice()) {
    return null
  }

  return (
    <div className="flex h-screen bg-gray-100">
      <Sidebar />
      <div className="flex-1 flex flex-col overflow-hidden">
        <Header />
        <main className="flex-1 overflow-x-hidden overflow-y-auto bg-gray-100 p-6">
          {children}
        </main>
      </div>
    </div>
  )
}


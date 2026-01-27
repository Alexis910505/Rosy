'use client'

import { useEffect, useState } from 'react'
import { useTranslations } from 'next-intl'
import api from '@/lib/api'
import { useAuthStore } from '@/store/authStore'

interface Staff {
  id: string
  name: string
  email: string
  phone: string
  is_active: boolean
  role: 'admin' | 'moderator' | 'employee'
  business?: Business // Solo presente cuando es super_admin
  business_id?: string
}

interface Business {
  id: string
  name: string
  code: string
}

export default function StaffPage() {
  const t = useTranslations()
  const { isSuperAdmin, isModerator } = useAuthStore()
  const [staff, setStaff] = useState<Staff[]>([])
  const [businesses, setBusinesses] = useState<Business[]>([])
  const [loading, setLoading] = useState(true)
  const [currentUserId, setCurrentUserId] = useState<string | null>(null)
  const [showModal, setShowModal] = useState(false)
  const [editingStaff, setEditingStaff] = useState<Staff | null>(null)
  const [showPassword, setShowPassword] = useState(false)
  const [formData, setFormData] = useState({
    name: '',
    email: '',
    phone: '',
    password: '',
    is_active: true,
    role: 'employee' as 'admin' | 'moderator' | 'employee',
    business_id: '',
  })

  useEffect(() => {
    fetchCurrentUser()
    fetchStaff()
    if (isSuperAdmin()) {
      fetchBusinesses()
    }
  }, [])

  const fetchCurrentUser = async () => {
    try {
      const response = await api.get('/auth/me')
      if (response.data?.id) {
        setCurrentUserId(response.data.id)
      }
    } catch (error) {
      console.error('Error fetching current user:', error)
    }
  }

  const fetchStaff = async () => {
    try {
      setLoading(true)
      const response = await api.get('/staff')
      console.log('Staff response:', response.data)
      const staffData = Array.isArray(response.data) ? response.data : response.data.data || []
      setStaff(staffData)
      console.log('Staff list:', staffData)
    } catch (error: any) {
      console.error('Error fetching staff:', error)
      console.error('Error response:', error.response?.data)
      alert(`${t('staff.loadError')}: ${error.response?.data?.message || error.message || t('common.error')}`)
      setStaff([])
    } finally {
      setLoading(false)
    }
  }

  const fetchBusinesses = async () => {
    try {
      const response = await api.get('/admin/businesses')
      setBusinesses(Array.isArray(response.data) ? response.data : response.data.data || [])
    } catch (error) {
      console.error('Error fetching businesses:', error)
    }
  }

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    
    // Validación: password requerido al crear
    if (!editingStaff && !formData.password) {
      alert(t('staff.passwordRequired'))
      return
    }

    // Validación: Moderador no puede editar el rol de un administrador
    if (isModerator() && editingStaff && editingStaff.role === 'admin') {
      alert('No puedes editar un administrador')
      return
    }

    try {
      // Validar que si es super_admin, se haya seleccionado una agencia
      if (isSuperAdmin() && !editingStaff && !formData.business_id) {
        alert('Debes seleccionar una agencia para crear el empleado')
        return
      }

      // Preparar los datos asegurándose de que los tipos sean correctos
      const payload: any = {
        name: formData.name.trim(),
        email: formData.email.trim(),
        password: formData.password,
        is_active: formData.is_active,
      }

      // Si es moderador editando, no permitir cambiar el rol
      if (isModerator() && editingStaff) {
        // Mantener el rol original si es admin (aunque no debería llegar aquí por la validación anterior)
        if (editingStaff.role === 'admin') {
          payload.role = 'admin'
        } else {
          // Si no es admin, forzar rol 'employee' (moderador solo puede crear empleados)
          payload.role = 'employee'
        }
      } else {
        // Si no es moderador o está creando, usar el rol del formulario
        payload.role = isModerator() ? 'employee' : formData.role
      }
      
      // Solo incluir campos opcionales si tienen valor
      if (formData.phone && formData.phone.trim()) {
        payload.phone = formData.phone.trim()
      }

      // Si es super_admin, incluir business_id
      if (isSuperAdmin() && formData.business_id) {
        payload.business_id = formData.business_id
      }
      
      if (editingStaff) {
        // Si está editando, solo enviar password si se proporcionó uno nuevo
        if (!payload.password || payload.password.trim() === '') {
          delete payload.password
        }
        await api.patch(`/staff/${editingStaff.id}`, payload)
      } else {
        await api.post('/staff', payload)
      }
      setShowModal(false)
      setEditingStaff(null)
      resetForm()
      fetchStaff()
    } catch (error: any) {
      console.error('Error saving staff:', error)
      console.error('Error response:', error.response?.data)
      
      let errorMessage = t('staff.saveError')
      
      if (error.response?.data) {
        const data = error.response.data
        
        // Manejar errores de validación de NestJS
        if (data.message && Array.isArray(data.message)) {
          errorMessage = data.message.map((m: string) => {
            // Formatear mensajes de validación
            if (typeof m === 'string') return m
            return Object.values(m).join(', ')
          }).join('\n')
        } else if (data.message) {
          errorMessage = data.message
        } else if (data.error?.message && Array.isArray(data.error.message)) {
          errorMessage = data.error.message.join('\n')
        } else if (data.error?.message) {
          errorMessage = data.error.message
        } else if (typeof data.error === 'string') {
          errorMessage = data.error
        }
      } else if (error.message) {
        errorMessage = error.message
      }
      
      alert(`Error: ${errorMessage}`)
    }
  }

  const resetForm = () => {
    setFormData({
      name: '',
      email: '',
      phone: '',
      password: '',
      is_active: true,
      role: 'employee',
      business_id: '',
    })
  }

  const handleOpenCreateModal = () => {
    setEditingStaff(null)
    // Resetear el formulario después de un pequeño delay para asegurar que se limpia
    setTimeout(() => {
      resetForm()
    }, 0)
    setShowModal(true)
  }

  const handleEdit = (staffMember: Staff) => {
    // Validación: Moderador no puede editar administradores
    if (isModerator() && staffMember.role === 'admin') {
      alert('No puedes editar un administrador')
      return
    }

    setEditingStaff(staffMember)
    setFormData({
      name: staffMember.name,
      email: staffMember.email,
      phone: staffMember.phone || '',
      password: '',
      is_active: staffMember.is_active,
      role: staffMember.role || 'employee',
      business_id: '',
    })
    setShowModal(true)
  }

  const handleDelete = async (id: string) => {
    // Validación: Moderador no puede eliminar su propio perfil
    if (isModerator() && currentUserId === id) {
      alert(t('staff.cannotDeleteSelf'))
      return
    }

    // Validación: Moderador no puede eliminar administradores
    const staffMember = staff.find(s => s.id === id)
    if (isModerator() && staffMember?.role === 'admin') {
      alert(t('staff.cannotDeleteAdmin'))
      return
    }

    if (confirm(t('staff.deleteConfirm'))) {
      try {
        await api.delete(`/staff/${id}`)
        fetchStaff()
      } catch (error: any) {
        console.error('Error deleting staff:', error)
        alert(error.response?.data?.message || 'Error al eliminar el empleado')
      }
    }
  }

  if (loading) {
    return (
      <div className="flex items-center justify-center h-64">
        <div className="animate-spin rounded-full h-12 w-12 border-b-2 border-pink-600"></div>
      </div>
    )
  }

  return (
    <div>
      <div className="flex justify-between items-center mb-6">
        <h1 className="text-3xl font-bold text-gray-900">{t('staff.title')}</h1>
        <button
          onClick={handleOpenCreateModal}
          className="bg-pink-600 text-white px-4 py-2 rounded-lg hover:bg-pink-700"
        >
          {t('staff.newStaff')}
        </button>
      </div>

      <div className="bg-white rounded-lg shadow overflow-hidden">
        {staff.length === 0 ? (
          <div className="p-8 text-center text-gray-500">
            <p className="text-lg mb-2">{t('common.loading')}</p>
            <p className="text-sm">{t('staff.newStaff')}</p>
          </div>
        ) : (
          <table className="min-w-full divide-y divide-gray-200">
            <thead className="bg-gray-50">
              <tr>
                <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase">{t('common.name')}</th>
                <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase">{t('common.email')}</th>
                <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase">{t('common.phone')}</th>
                {isSuperAdmin() && (
                  <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase">{t('staff.role')}</th>
                )}
                {isSuperAdmin() && (
                  <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase">{t('staff.business')}</th>
                )}
                <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase">{t('common.active')}</th>
                <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase">{t('common.actions')}</th>
              </tr>
            </thead>
            <tbody className="bg-white divide-y divide-gray-200">
              {staff.map((staffMember) => (
              <tr key={staffMember.id}>
                <td className="px-6 py-4 whitespace-nowrap text-sm font-medium text-gray-900">
                  {staffMember.name}
                </td>
                <td className="px-6 py-4 whitespace-nowrap text-sm text-gray-900">
                  {staffMember.email}
                </td>
                <td className="px-6 py-4 whitespace-nowrap text-sm text-gray-900">
                  {staffMember.phone || '-'}
                </td>
                {isSuperAdmin() && (
                  <td className="px-6 py-4 whitespace-nowrap">
                    <span
                      className={`px-2 inline-flex text-xs leading-5 font-semibold rounded-full ${
                        staffMember.role === 'admin'
                          ? 'bg-purple-100 text-purple-800'
                          : staffMember.role === 'moderator'
                          ? 'bg-blue-100 text-blue-800'
                          : 'bg-gray-100 text-gray-800'
                      }`}
                    >
                      {staffMember.role === 'admin' ? t('roles.admin') : staffMember.role === 'moderator' ? t('roles.moderator') : t('roles.employee')}
                    </span>
                  </td>
                )}
                {isSuperAdmin() && (
                  <td className="px-6 py-4 whitespace-nowrap text-sm text-gray-900">
                    {staffMember.business ? (
                      <div>
                        <div className="font-medium">{staffMember.business.name}</div>
                        <div className="text-xs text-gray-500">({staffMember.business.code})</div>
                      </div>
                    ) : (
                      <span className="text-gray-400">-</span>
                    )}
                  </td>
                )}
                <td className="px-6 py-4 whitespace-nowrap">
                  <span
                    className={`px-2 inline-flex text-xs leading-5 font-semibold rounded-full ${
                      staffMember.is_active
                        ? 'bg-green-100 text-green-800'
                        : 'bg-red-100 text-red-800'
                    }`}
                  >
                    {staffMember.is_active ? t('common.active') : t('common.inactive')}
                  </span>
                </td>
                <td className="px-6 py-4 whitespace-nowrap text-sm font-medium space-x-2">
                  {/* Moderador no puede editar administradores */}
                  {!(isModerator() && staffMember.role === 'admin') && (
                    <button
                      onClick={() => handleEdit(staffMember)}
                      className="text-pink-600 hover:text-pink-900"
                    >
                      {t('common.edit')}
                    </button>
                  )}
                  {/* Moderador no puede eliminar su propio perfil ni administradores */}
                  {!(isModerator() && (currentUserId === staffMember.id || staffMember.role === 'admin')) && (
                    <button
                      onClick={() => handleDelete(staffMember.id)}
                      className="text-red-600 hover:text-red-900"
                    >
                      {t('common.delete')}
                    </button>
                  )}
                </td>
              </tr>
            ))}
          </tbody>
        </table>
        )}
      </div>

      {showModal && (
        <div className="fixed inset-0 bg-gray-600 bg-opacity-50 overflow-y-auto h-full w-full z-50">
          <div className="relative top-20 mx-auto p-5 border w-96 shadow-lg rounded-md bg-white">
            <h3 className="text-lg font-bold text-gray-900 mb-4">
              {editingStaff ? t('staff.editStaff') : t('staff.createStaff')}
            </h3>
            <form onSubmit={handleSubmit} className="space-y-4" autoComplete="off">
              <div>
                <label className="block text-sm font-medium text-gray-700">{t('common.name')}</label>
                <input
                  type="text"
                  required
                  className="mt-1 block w-full px-3 py-2 rounded-md border border-gray-300 shadow-sm bg-white text-gray-900 placeholder-gray-400 focus:outline-none focus:ring-2 focus:ring-pink-500 focus:border-pink-500"
                  value={formData.name}
                  onChange={(e) => setFormData({ ...formData, name: e.target.value })}
                />
              </div>
              <div>
                <label className="block text-sm font-medium text-gray-700">{t('common.email')}</label>
                <input
                  type="email"
                  required
                  autoComplete="off"
                  className="mt-1 block w-full px-3 py-2 rounded-md border border-gray-300 shadow-sm bg-white text-gray-900 placeholder-gray-400 focus:outline-none focus:ring-2 focus:ring-pink-500 focus:border-pink-500"
                  value={formData.email}
                  onChange={(e) => setFormData({ ...formData, email: e.target.value })}
                />
              </div>
              <div>
                <label className="block text-sm font-medium text-gray-700">{t('common.phone')}</label>
                <input
                  type="tel"
                  className="mt-1 block w-full px-3 py-2 rounded-md border border-gray-300 shadow-sm bg-white text-gray-900 placeholder-gray-400 focus:outline-none focus:ring-2 focus:ring-pink-500 focus:border-pink-500"
                  value={formData.phone}
                  onChange={(e) => setFormData({ ...formData, phone: e.target.value })}
                />
              </div>
              {!isModerator() && (
                <div>
                  <label className="block text-sm font-medium text-gray-700">{t('staff.role')}</label>
                  <select
                    required
                    disabled={isModerator() && editingStaff?.role === 'admin'}
                    className="mt-1 block w-full px-3 py-2 rounded-md border border-gray-300 shadow-sm bg-white text-gray-900 focus:outline-none focus:ring-2 focus:ring-pink-500 focus:border-pink-500 disabled:bg-gray-100 disabled:cursor-not-allowed"
                    value={formData.role}
                    onChange={(e) => setFormData({ ...formData, role: e.target.value as 'admin' | 'moderator' | 'employee' })}
                  >
                    <option value="employee">{t('roles.employee')}</option>
                    <option value="moderator">{t('roles.moderator')}</option>
                    <option value="admin">{t('roles.admin')}</option>
                  </select>
                  {isModerator() && editingStaff?.role === 'admin' && (
                    <p className="mt-1 text-sm text-red-600">{t('staff.cannotEditAdmin')}</p>
                  )}
                </div>
              )}
              {isSuperAdmin() && !editingStaff && (
                <div>
                  <label className="block text-sm font-medium text-gray-700">{t('staff.business')} *</label>
                  <select
                    required
                    className="mt-1 block w-full px-3 py-2 rounded-md border border-gray-300 shadow-sm bg-white text-gray-900 focus:outline-none focus:ring-2 focus:ring-pink-500 focus:border-pink-500"
                    value={formData.business_id}
                    onChange={(e) => setFormData({ ...formData, business_id: e.target.value })}
                  >
                    <option value="">-- {t('common.filter')} --</option>
                    {businesses.map((business) => (
                      <option key={business.id} value={business.id}>
                        {business.name} ({business.code})
                      </option>
                    ))}
                  </select>
                </div>
              )}
              {(!editingStaff || formData.password) && (
                <div>
                  <label className="block text-sm font-medium text-gray-700">
                    {editingStaff ? t('staff.newPassword') : t('common.password')}
                  </label>
                  <div className="relative">
                    <input
                      type={showPassword ? 'text' : 'password'}
                      required={!editingStaff}
                      autoComplete="new-password"
                      className="mt-1 block w-full px-3 pr-10 py-2 rounded-md border border-gray-300 shadow-sm bg-white text-gray-900 placeholder-gray-400 focus:outline-none focus:ring-2 focus:ring-pink-500 focus:border-pink-500"
                      value={formData.password}
                      onChange={(e) => setFormData({ ...formData, password: e.target.value })}
                    />
                    <button
                      type="button"
                      onClick={() => setShowPassword(!showPassword)}
                      className="absolute inset-y-0 right-0 pr-3 flex items-center text-gray-600 hover:text-pink-500 transition-colors duration-200"
                      title={showPassword ? t('common.hidePassword') : t('common.showPassword')}
                    >
                      {showPassword ? (
                        <svg
                          className="h-5 w-5 text-pink-400"
                          fill="none"
                          stroke="currentColor"
                          viewBox="0 0 24 24"
                        >
                          <path
                            strokeLinecap="round"
                            strokeLinejoin="round"
                            strokeWidth={2}
                            d="M13.875 18.825A10.05 10.05 0 0112 19c-4.478 0-8.268-2.943-9.543-7a9.97 9.97 0 011.563-3.029m5.858.908a3 3 0 114.243 4.243M9.878 9.878l4.242 4.242M9.88 9.88l-3.29-3.29m7.532 7.532l3.29 3.29M3 3l3.59 3.59m0 0A9.953 9.953 0 0112 5c4.478 0 8.268 2.943 9.543 7a10.025 10.025 0 01-4.132 5.411m0 0L21 21"
                          />
                        </svg>
                      ) : (
                        <svg
                          className="h-5 w-5 text-gray-600"
                          fill="none"
                          stroke="currentColor"
                          viewBox="0 0 24 24"
                        >
                          <path
                            strokeLinecap="round"
                            strokeLinejoin="round"
                            strokeWidth={2}
                            d="M15 12a3 3 0 11-6 0 3 3 0 016 0z"
                          />
                          <path
                            strokeLinecap="round"
                            strokeLinejoin="round"
                            strokeWidth={2}
                            d="M2.458 12C3.732 7.943 7.523 5 12 5c4.478 0 8.268 2.943 9.542 7-1.274 4.057-5.064 7-9.542 7-4.477 0-8.268-2.943-9.542-7z"
                          />
                        </svg>
                      )}
                    </button>
                  </div>
                </div>
              )}
              <div className="flex items-center">
                <input
                  type="checkbox"
                  className="rounded border-gray-300 text-pink-600 focus:ring-pink-500"
                  checked={formData.is_active}
                  onChange={(e) => setFormData({ ...formData, is_active: e.target.checked })}
                />
                <label className="ml-2 block text-sm text-gray-700">{t('common.active')}</label>
              </div>
              <div className="flex space-x-2">
                <button
                  type="submit"
                  className="flex-1 bg-pink-600 text-white px-4 py-2 rounded-lg hover:bg-pink-700"
                >
                  {t('common.save')}
                </button>
                <button
                  type="button"
                  onClick={() => {
                    setShowModal(false)
                    setEditingStaff(null)
                    // Resetear el formulario después de cerrar el modal
                    setTimeout(() => {
                      resetForm()
                    }, 100)
                  }}
                  className="flex-1 bg-gray-300 text-gray-700 px-4 py-2 rounded-lg hover:bg-gray-400"
                >
                  {t('common.cancel')}
                </button>
              </div>
            </form>
          </div>
        </div>
      )}
    </div>
  )
}


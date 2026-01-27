'use client'

import { useEffect, useState } from 'react'
import { useTranslations, useLocale } from 'next-intl'
import { useRouter } from 'next/navigation'
import api from '@/lib/api'
import { useAuthStore } from '@/store/authStore'

interface Customer {
  id: string
  name: string
  email: string | null
  phone: string | null
  is_active: boolean
  is_temporary?: boolean // true si fue creado por un empleado, false si se registró en la app
  created_at: string
  business?: {
    id: string
    name: string
  }
  business_id: string | null
}

export default function CustomersPage() {
  const t = useTranslations()
  const locale = useLocale()
  const router = useRouter()
  const { isSuperAdmin, isAdmin, isModerator } = useAuthStore()
  const [customers, setCustomers] = useState<Customer[]>([])
  const [loading, setLoading] = useState(true)
  const [selectedBusiness, setSelectedBusiness] = useState<string | null>(null)
  const [businesses, setBusinesses] = useState<any[]>([])
  const [editingCustomer, setEditingCustomer] = useState<Customer | null>(null)
  const [showModal, setShowModal] = useState(false)
  const [isCreating, setIsCreating] = useState(false)
  const [showPassword, setShowPassword] = useState(false)
  const [formData, setFormData] = useState({
    name: '',
    email: '',
    phone: '',
    password: '',
    is_active: true,
  })

  useEffect(() => {
    if (isSuperAdmin()) {
      fetchBusinesses()
    }
    fetchCustomers()
  }, [selectedBusiness])

  const fetchBusinesses = async () => {
    try {
      const response = await api.get('/admin/businesses')
      setBusinesses(Array.isArray(response.data) ? response.data : response.data.data || [])
    } catch (error) {
      console.error('Error fetching businesses:', error)
    }
  }

  const fetchCustomers = async () => {
    try {
      setLoading(true)
      // Para super admin, obtener todos los clientes
      // Para admin/moderator, obtener solo los de su agencia
      const response = await api.get('/customers')
      let customersData = Array.isArray(response.data) ? response.data : []
      
      // Si es super admin y hay una agencia seleccionada, filtrar
      if (isSuperAdmin() && selectedBusiness) {
        customersData = customersData.filter((c: Customer) => c.business_id === selectedBusiness)
      }
      
      // Asegurar que todos los clientes tengan is_temporary definido (por defecto false)
      customersData = customersData.map((c: Customer) => ({
        ...c,
        is_temporary: c.is_temporary ?? false,
      }))
      
      setCustomers(customersData)
    } catch (error) {
      console.error('Error fetching customers:', error)
      alert(t('customers.loadError'))
    } finally {
      setLoading(false)
    }
  }

  const handleOpenCreateModal = () => {
    setIsCreating(true)
    setEditingCustomer(null)
    setFormData({
      name: '',
      email: '',
      phone: '',
      password: '',
      is_active: true,
    })
    setShowModal(true)
  }

  const handleEdit = (customer: Customer) => {
    setIsCreating(false)
    setEditingCustomer(customer)
    setFormData({
      name: customer.name,
      email: customer.email || '',
      phone: customer.phone || '',
      password: '',
      is_active: customer.is_active,
    })
    setShowModal(true)
  }

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()

    try {
      if (isCreating) {
        // Validar que al menos email o phone estén presentes
        if (!formData.email && !formData.phone) {
          alert(t('customers.emailOrPhoneRequired'))
          return
        }
        // Validar que la contraseña esté presente al crear
        if (!formData.password) {
          alert(t('customers.passwordRequired'))
          return
        }
        
        const payload: any = {
          name: formData.name.trim(),
          password: formData.password,
          is_active: formData.is_active,
        }
        
        if (formData.email) {
          payload.email = formData.email.trim()
        }
        if (formData.phone) {
          payload.phone = formData.phone.trim()
        }
        
        await api.post('/customers', payload)
        alert(t('customers.createdSuccess'))
      } else {
        if (!editingCustomer) return
        
        const payload: any = {
          name: formData.name.trim(),
          is_active: formData.is_active,
          // is_temporary no se puede modificar - es automático
        }
        
        if (formData.email) {
          payload.email = formData.email.trim()
        } else {
          payload.email = null
        }
        
        if (formData.phone) {
          payload.phone = formData.phone.trim()
        } else {
          payload.phone = null
        }
        
        // Solo incluir password si se proporcionó uno nuevo
        if (formData.password) {
          payload.password = formData.password
        }
        
        await api.patch(`/customers/${editingCustomer.id}`, payload)
        alert(t('customers.updatedSuccess'))
      }
      
      setShowModal(false)
      setEditingCustomer(null)
      setIsCreating(false)
      fetchCustomers()
    } catch (error: any) {
      console.error('Error saving customer:', error)
      alert(error.response?.data?.message || (isCreating ? t('customers.saveErrorCreate') : t('customers.saveErrorUpdate')))
    }
  }

  const getStatusColor = (isActive: boolean) => {
    return isActive
      ? 'bg-green-100 text-green-800'
      : 'bg-red-100 text-red-800'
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
        <h1 className="text-3xl font-bold text-gray-900">{t('customers.title')}</h1>
        <div className="flex items-center space-x-3">
          {(isAdmin() || isModerator()) && (
            <button
              onClick={handleOpenCreateModal}
              className="bg-gradient-to-r from-pink-500 to-purple-500 text-white px-4 py-2 rounded-lg hover:from-pink-600 hover:to-purple-600 transition-all"
            >
              {t('customers.newCustomer')}
            </button>
          )}
          {isSuperAdmin() && businesses.length > 0 && (
            <div className="flex items-center space-x-3">
              <label htmlFor="business-select" className="text-sm font-medium text-gray-700">
                {t('common.filter')}:
              </label>
              <select
                id="business-select"
                value={selectedBusiness || ''}
                onChange={(e) => setSelectedBusiness(e.target.value || null)}
                className="border border-gray-300 rounded-lg px-4 py-2 focus:ring-2 focus:ring-pink-500 focus:border-pink-500 bg-white text-gray-900"
              >
                <option value="">{t('dashboard.businesses')}</option>
                {businesses.map((business) => (
                  <option key={business.id} value={business.id}>
                    {business.name}
                  </option>
                ))}
              </select>
            </div>
          )}
        </div>
      </div>

      <div className="bg-white rounded-lg shadow overflow-hidden">
        {customers.length === 0 ? (
          <div className="p-8 text-center text-gray-500">
            <p className="text-lg">{t('customers.noCustomers')}</p>
            {isSuperAdmin() && !selectedBusiness && (
              <p className="text-sm mt-2">{t('customers.selectBusinessToView')}</p>
            )}
          </div>
        ) : (
          <table className="min-w-full divide-y divide-gray-200">
            <thead className="bg-gray-50">
              <tr>
                <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase">
                  {t('common.name')}
                </th>
                <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase">
                  {t('common.email')}
                </th>
                <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase">
                  {t('common.phone')}
                </th>
                {isSuperAdmin() && (
                  <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase">
                    {t('staff.business')}
                  </th>
                )}
                <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase">
                  {t('customers.type')}
                </th>
                <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase">
                  {t('common.active')}
                </th>
                <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase">
                  {t('customers.date')}
                </th>
                <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase">
                  {t('common.actions')}
                </th>
              </tr>
            </thead>
            <tbody className="bg-white divide-y divide-gray-200">
              {customers.map((customer) => (
                <tr key={customer.id}>
                  <td className="px-6 py-4 whitespace-nowrap text-sm font-medium text-gray-900">
                    {customer.name}
                  </td>
                  <td className="px-6 py-4 whitespace-nowrap text-sm text-gray-500">
                    {customer.email || '-'}
                  </td>
                  <td className="px-6 py-4 whitespace-nowrap text-sm text-gray-500">
                    {customer.phone || '-'}
                  </td>
                  {isSuperAdmin() && (
                    <td className="px-6 py-4 whitespace-nowrap text-sm text-gray-500">
                      {customer.business?.name || '-'}
                    </td>
                  )}
                  <td className="px-6 py-4 whitespace-nowrap">
                    <span
                      className={`px-2 inline-flex text-xs leading-5 font-semibold rounded-full ${
                        customer.is_temporary
                          ? 'bg-orange-100 text-orange-800'
                          : 'bg-blue-100 text-blue-800'
                      }`}
                    >
                      {customer.is_temporary ? t('customers.temporary') : t('customers.registered')}
                    </span>
                  </td>
                  <td className="px-6 py-4 whitespace-nowrap">
                    <span
                      className={`px-2 inline-flex text-xs leading-5 font-semibold rounded-full ${getStatusColor(
                        customer.is_active,
                      )}`}
                    >
                      {customer.is_active ? t('common.active') : t('common.inactive')}
                    </span>
                  </td>
                  <td className="px-6 py-4 whitespace-nowrap text-sm text-gray-500">
                    {new Date(customer.created_at).toLocaleDateString(locale === 'es' ? 'es-ES' : 'en-US')}
                  </td>
                  <td className="px-6 py-4 whitespace-nowrap text-sm font-medium">
                    <button
                      onClick={() => handleEdit(customer)}
                      className="text-pink-600 hover:text-pink-900"
                    >
                      {t('common.edit')}
                    </button>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        )}
      </div>

      {/* Modal de creación/edición */}
      {showModal && (
        <div className="fixed inset-0 bg-gray-600 bg-opacity-50 overflow-y-auto h-full w-full z-50">
          <div className="relative top-20 mx-auto p-5 border w-96 shadow-lg rounded-md bg-white">
            <div className="mt-3">
              <h3 className="text-lg font-medium text-gray-900 mb-4">
                {isCreating ? t('customers.createCustomer') : t('customers.editCustomer')}
              </h3>
              <form onSubmit={handleSubmit}>
                <div className="mb-4">
                  <label className="block text-sm font-medium text-gray-700">{t('common.name')}</label>
                  <input
                    type="text"
                    required
                    className="mt-1 block w-full px-3 py-2 rounded-md border border-gray-300 shadow-sm focus:outline-none focus:ring-2 focus:ring-pink-500 focus:border-pink-500 bg-white text-gray-900"
                    value={formData.name}
                    onChange={(e) => setFormData({ ...formData, name: e.target.value })}
                  />
                </div>
                <div className="mb-4">
                  <label className="block text-sm font-medium text-gray-700">{t('common.email')}</label>
                  <input
                    type="email"
                    className="mt-1 block w-full px-3 py-2 rounded-md border border-gray-300 shadow-sm focus:outline-none focus:ring-2 focus:ring-pink-500 focus:border-pink-500 bg-white text-gray-900"
                    value={formData.email}
                    onChange={(e) => setFormData({ ...formData, email: e.target.value })}
                  />
                </div>
                <div className="mb-4">
                  <label className="block text-sm font-medium text-gray-700">{t('common.phone')}</label>
                  <input
                    type="tel"
                    className="mt-1 block w-full px-3 py-2 rounded-md border border-gray-300 shadow-sm focus:outline-none focus:ring-2 focus:ring-pink-500 focus:border-pink-500 bg-white text-gray-900"
                    value={formData.phone}
                    onChange={(e) => setFormData({ ...formData, phone: e.target.value })}
                    placeholder={t('customers.optional')}
                  />
                </div>
                {isCreating && (
                  <div className="mb-4">
                    <label className="block text-sm font-medium text-gray-700">
                      {t('common.password')} <span className="text-red-500">*</span>
                    </label>
                    <div className="relative">
                      <input
                        type={showPassword ? 'text' : 'password'}
                        required={isCreating}
                        className="mt-1 block w-full px-3 pr-10 py-2 rounded-md border border-gray-300 shadow-sm focus:outline-none focus:ring-2 focus:ring-pink-500 focus:border-pink-500 bg-white text-gray-900"
                        value={formData.password}
                        onChange={(e) => setFormData({ ...formData, password: e.target.value })}
                        placeholder={t('customers.passwordMinLength')}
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
                {!isCreating && (
                  <div className="mb-4">
                    <label className="block text-sm font-medium text-gray-700">
                      {t('customers.newPassword')}
                    </label>
                    <div className="relative">
                      <input
                        type={showPassword ? 'text' : 'password'}
                        className="mt-1 block w-full px-3 pr-10 py-2 rounded-md border border-gray-300 shadow-sm focus:outline-none focus:ring-2 focus:ring-pink-500 focus:border-pink-500 bg-white text-gray-900"
                        value={formData.password}
                        onChange={(e) => setFormData({ ...formData, password: e.target.value })}
                        placeholder={t('customers.passwordPlaceholder')}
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
                <div className="mb-4">
                  <label className="flex items-center">
                    <input
                      type="checkbox"
                      className="rounded border-gray-300 text-pink-600 focus:ring-pink-500"
                      checked={formData.is_active}
                      onChange={(e) => setFormData({ ...formData, is_active: e.target.checked })}
                    />
                    <span className="ml-2 text-sm text-gray-700">{t('common.active')}</span>
                  </label>
                </div>
                <div className="flex justify-end space-x-3">
                  <button
                    type="button"
                    onClick={() => {
                      setShowModal(false)
                      setEditingCustomer(null)
                      setIsCreating(false)
                    }}
                    className="px-4 py-2 bg-gray-300 text-gray-700 rounded-lg hover:bg-gray-400"
                  >
                    {t('common.cancel')}
                  </button>
                  <button
                    type="submit"
                    className="px-4 py-2 bg-gradient-to-r from-pink-500 to-purple-500 text-white rounded-lg hover:from-pink-600 hover:to-purple-600"
                  >
                    {isCreating ? t('common.create') : t('common.save')}
                  </button>
                </div>
              </form>
            </div>
          </div>
        </div>
      )}
    </div>
  )
}


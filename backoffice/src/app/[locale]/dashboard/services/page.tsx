'use client'

import { useEffect, useState } from 'react'
import { useTranslations } from 'next-intl'
import api from '@/lib/api'
import { useAuthStore } from '@/store/authStore'

interface Business {
  id: string
  name: string
  email?: string
  code?: string
}

interface Service {
  id: string
  name: string
  description: string
  price: number
  duration_min: number
  category: string
  is_active: boolean
  business_id?: string | null
  business?: Business
}

type SortColumn = 'name' | 'price' | 'duration_min' | 'category' | null
type SortDirection = 'asc' | 'desc'

export default function ServicesPage() {
  const t = useTranslations()
  const { isSuperAdmin } = useAuthStore()
  const isCurrentUserSuperAdmin = isSuperAdmin()
  const [services, setServices] = useState<Service[]>([])
  const [loading, setLoading] = useState(true)
  const [showModal, setShowModal] = useState(false)
  const [editingService, setEditingService] = useState<Service | null>(null)
  const [sortColumn, setSortColumn] = useState<SortColumn>(null)
  const [sortDirection, setSortDirection] = useState<SortDirection>('asc')
  const [formData, setFormData] = useState({
    name: '',
    description: '',
    price: '',
    duration_min: '',
    category: '',
    is_active: true,
  })

  useEffect(() => {
    fetchServices()
  }, [])

  const fetchServices = async () => {
    try {
      const response = await api.get('/services')
      const servicesData = Array.isArray(response.data) ? response.data : response.data.data || []
      
      // Convertir price y duration_min a números (vienen como strings desde la BD)
      const services = servicesData.map((service: any) => ({
        ...service,
        price: typeof service.price === 'string' ? parseFloat(service.price) : service.price,
        duration_min: typeof service.duration_min === 'string' ? parseInt(service.duration_min) : service.duration_min,
      }))
      
      setServices(services)
    } catch (error) {
      console.error('Error fetching services:', error)
    } finally {
      setLoading(false)
    }
  }

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    
    // Validar campos requeridos
    if (!formData.name.trim()) {
      alert(t('services.nameRequired'))
      return
    }
    
    const price = parseFloat(formData.price)
    if (isNaN(price) || price < 0) {
      alert(t('services.priceRequired'))
      return
    }
    
    const duration = parseInt(formData.duration_min)
    if (isNaN(duration) || duration < 1) {
      alert(t('services.durationRequired'))
      return
    }
    
    try {
      // Preparar payload: convertir strings vacíos a undefined para campos opcionales
      const payload: any = {
        name: formData.name.trim(),
        price: price,
        duration_min: duration,
        is_active: formData.is_active,
      }
      
      // Solo incluir campos opcionales si tienen valor
      if (formData.description && formData.description.trim()) {
        payload.description = formData.description.trim()
      }
      
      if (formData.category && formData.category.trim()) {
        payload.category = formData.category.trim()
      }

      if (editingService) {
        await api.patch(`/services/${editingService.id}`, payload)
      } else {
        await api.post('/services', payload)
      }
      setShowModal(false)
      setEditingService(null)
      resetForm()
      fetchServices()
    } catch (error: any) {
      console.error('Error saving service:', error)
      console.error('Error response:', error.response?.data)
      
      let errorMessage = t('services.saveError')
      
      if (error.response?.data) {
        // Manejar errores de validación de NestJS
        if (Array.isArray(error.response.data.message)) {
          errorMessage = error.response.data.message.join(', ')
        } else if (error.response.data.message) {
          errorMessage = error.response.data.message
        } else if (error.response.data.error) {
          if (Array.isArray(error.response.data.error)) {
            errorMessage = error.response.data.error.join(', ')
          } else if (typeof error.response.data.error === 'string') {
            errorMessage = error.response.data.error
          } else if (error.response.data.error.message) {
            errorMessage = error.response.data.error.message
          }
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
      description: '',
      price: '',
      duration_min: '',
      category: '',
      is_active: true,
    })
  }

  const handleEdit = (service: Service) => {
    setEditingService(service)
    setFormData({
      name: service.name,
      description: service.description || '',
      price: service.price.toString(),
      duration_min: service.duration_min.toString(),
      category: service.category || '',
      is_active: service.is_active,
    })
    setShowModal(true)
  }

  const handleDelete = async (id: string) => {
    if (confirm(t('services.deleteConfirm'))) {
      try {
        await api.delete(`/services/${id}`)
        fetchServices()
      } catch (error) {
        console.error('Error deleting service:', error)
      }
    }
  }

  const handleSort = (column: SortColumn) => {
    if (sortColumn === column) {
      // Si ya está ordenado por esta columna, cambiar la dirección
      setSortDirection(sortDirection === 'asc' ? 'desc' : 'asc')
    } else {
      // Si es una nueva columna, ordenar ascendente
      setSortColumn(column)
      setSortDirection('asc')
    }
  }

  const sortedServices = [...services].sort((a, b) => {
    if (!sortColumn) return 0

    let aValue: any
    let bValue: any

    switch (sortColumn) {
      case 'name':
        aValue = a.name.toLowerCase()
        bValue = b.name.toLowerCase()
        break
      case 'price':
        aValue = typeof a.price === 'number' ? a.price : parseFloat(String(a.price || '0'))
        bValue = typeof b.price === 'number' ? b.price : parseFloat(String(b.price || '0'))
        break
      case 'duration_min':
        aValue = typeof a.duration_min === 'number' ? a.duration_min : parseInt(String(a.duration_min || '0'), 10)
        bValue = typeof b.duration_min === 'number' ? b.duration_min : parseInt(String(b.duration_min || '0'), 10)
        break
      case 'category':
        aValue = (a.category || '').toLowerCase()
        bValue = (b.category || '').toLowerCase()
        break
      default:
        return 0
    }

    if (aValue < bValue) return sortDirection === 'asc' ? -1 : 1
    if (aValue > bValue) return sortDirection === 'asc' ? 1 : -1
    return 0
  })

  const getSortIcon = (column: SortColumn) => {
    if (sortColumn !== column) {
      return <span className="text-gray-400 ml-1">↕️</span>
    }
    return <span className="ml-1">{sortDirection === 'asc' ? '↑' : '↓'}</span>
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
        <h1 className="text-3xl font-bold text-gray-900">{t('services.title')}</h1>
        <button
          onClick={() => {
            resetForm()
            setEditingService(null)
            setShowModal(true)
          }}
          className="bg-pink-600 text-white px-4 py-2 rounded-lg hover:bg-pink-700"
        >
          {t('services.newService')}
        </button>
      </div>

      <div className="bg-white rounded-lg shadow overflow-hidden">
        <table className="min-w-full divide-y divide-gray-200">
          <thead className="bg-gray-50">
            <tr>
              <th 
                className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase cursor-pointer hover:bg-gray-100 select-none"
                onClick={() => handleSort('name')}
              >
                <div className="flex items-center">
                  {t('common.name')}
                  {getSortIcon('name')}
                </div>
              </th>
              <th 
                className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase cursor-pointer hover:bg-gray-100 select-none"
                onClick={() => handleSort('price')}
              >
                <div className="flex items-center">
                  {t('services.price')}
                  {getSortIcon('price')}
                </div>
              </th>
              <th 
                className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase cursor-pointer hover:bg-gray-100 select-none"
                onClick={() => handleSort('duration_min')}
              >
                <div className="flex items-center">
                  {t('services.duration')}
                  {getSortIcon('duration_min')}
                </div>
              </th>
              <th 
                className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase cursor-pointer hover:bg-gray-100 select-none"
                onClick={() => handleSort('category')}
              >
                <div className="flex items-center">
                  {t('services.category')}
                  {getSortIcon('category')}
                </div>
              </th>
              {isCurrentUserSuperAdmin && (
                <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase">{t('staff.business')}</th>
              )}
              <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase">{t('common.active')}</th>
              <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase">{t('common.actions')}</th>
            </tr>
          </thead>
          <tbody className="bg-white divide-y divide-gray-200">
            {sortedServices.map((service) => (
              <tr key={service.id}>
                <td className="px-6 py-4 whitespace-nowrap">
                  <div className="text-sm font-medium text-gray-900">{service.name}</div>
                  <div className="text-sm text-gray-500">{service.description}</div>
                </td>
                <td className="px-6 py-4 whitespace-nowrap text-sm text-gray-900">
                  ${typeof service.price === 'number' ? service.price.toFixed(2) : parseFloat(service.price || 0).toFixed(2)}
                </td>
                <td className="px-6 py-4 whitespace-nowrap text-sm text-gray-900">
                  {service.duration_min} min
                </td>
                <td className="px-6 py-4 whitespace-nowrap text-sm text-gray-900">
                  {service.category || '-'}
                </td>
                {isCurrentUserSuperAdmin && (
                  <td className="px-6 py-4 whitespace-nowrap text-sm text-gray-900">
                    {service.business ? (
                      <div>
                        <div className="font-medium">{service.business.name}</div>
                        {service.business.code && (
                          <div className="text-xs text-gray-500">{service.business.code}</div>
                        )}
                      </div>
                    ) : (
                      <span className="text-gray-400 italic">{t('customers.noAgency')}</span>
                    )}
                  </td>
                )}
                <td className="px-6 py-4 whitespace-nowrap">
                  <span
                    className={`px-2 inline-flex text-xs leading-5 font-semibold rounded-full ${
                      service.is_active
                        ? 'bg-green-100 text-green-800'
                        : 'bg-red-100 text-red-800'
                    }`}
                  >
                    {service.is_active ? t('common.active') : t('common.inactive')}
                  </span>
                </td>
                <td className="px-6 py-4 whitespace-nowrap text-sm font-medium space-x-2">
                  <button
                    onClick={() => handleEdit(service)}
                    className="text-pink-600 hover:text-pink-900"
                  >
                    {t('common.edit')}
                  </button>
                  <button
                    onClick={() => handleDelete(service.id)}
                    className="text-red-600 hover:text-red-900"
                  >
                    {t('common.delete')}
                  </button>
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>

      {showModal && (
        <div className="fixed inset-0 bg-gray-600 bg-opacity-50 overflow-y-auto h-full w-full z-50">
          <div className="relative top-20 mx-auto p-5 border w-96 shadow-lg rounded-md bg-white">
            <h3 className="text-lg font-bold text-gray-900 mb-4">
              {editingService ? t('services.editService') : t('services.createService')}
            </h3>
            <form onSubmit={handleSubmit} className="space-y-4">
              <div>
                <label className="block text-sm font-medium text-gray-700">{t('services.serviceName')}</label>
                <input
                  type="text"
                  required
                  className="mt-1 block w-full px-3 py-2 rounded-md border border-gray-300 shadow-sm bg-white text-gray-900 placeholder-gray-400 focus:outline-none focus:ring-2 focus:ring-pink-500 focus:border-pink-500"
                  value={formData.name}
                  onChange={(e) => setFormData({ ...formData, name: e.target.value })}
                />
              </div>
              <div>
                <label className="block text-sm font-medium text-gray-700">{t('services.description')}</label>
                <textarea
                  className="mt-1 block w-full px-3 py-2 rounded-md border border-gray-300 shadow-sm bg-white text-gray-900 placeholder-gray-400 focus:outline-none focus:ring-2 focus:ring-pink-500 focus:border-pink-500 resize-none"
                  value={formData.description}
                  onChange={(e) => setFormData({ ...formData, description: e.target.value })}
                />
              </div>
              <div>
                <label className="block text-sm font-medium text-gray-700">{t('services.price')}</label>
                <input
                  type="number"
                  step="0.01"
                  required
                  className="mt-1 block w-full px-3 py-2 rounded-md border border-gray-300 shadow-sm bg-white text-gray-900 placeholder-gray-400 focus:outline-none focus:ring-2 focus:ring-pink-500 focus:border-pink-500"
                  value={formData.price}
                  onChange={(e) => setFormData({ ...formData, price: e.target.value })}
                />
              </div>
              <div>
                <label className="block text-sm font-medium text-gray-700">{t('services.duration')}</label>
                <input
                  type="number"
                  required
                  className="mt-1 block w-full px-3 py-2 rounded-md border border-gray-300 shadow-sm bg-white text-gray-900 placeholder-gray-400 focus:outline-none focus:ring-2 focus:ring-pink-500 focus:border-pink-500"
                  value={formData.duration_min}
                  onChange={(e) => setFormData({ ...formData, duration_min: e.target.value })}
                />
              </div>
              <div>
                <label className="block text-sm font-medium text-gray-700">{t('services.category')}</label>
                <input
                  type="text"
                  className="mt-1 block w-full px-3 py-2 rounded-md border border-gray-300 shadow-sm bg-white text-gray-900 placeholder-gray-400 focus:outline-none focus:ring-2 focus:ring-pink-500 focus:border-pink-500"
                  value={formData.category}
                  onChange={(e) => setFormData({ ...formData, category: e.target.value })}
                />
              </div>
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
                    setEditingService(null)
                    resetForm()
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


'use client'

import { useState, useEffect } from 'react'
import { useTranslations } from 'next-intl'
import { useRouter } from '@/i18n/routing'
import { useParams } from 'next/navigation'
import api from '@/lib/api'

interface Business {
  id: string
  name: string
  email: string
  code: string
  phone?: string
  address?: string
  logo_url?: string
}

interface Staff {
  id: string
  name: string
  email: string
  phone?: string
  is_active: boolean
  business_id?: string
  business?: Business
}

interface Service {
  id: string
  name: string
  description?: string
  price: number
  duration_min: number
  category?: string
  is_active: boolean
  business_id?: string | null
  business?: Business
}

export default function BusinessDetailPage() {
  const t = useTranslations()
  const router = useRouter()
  const params = useParams()
  const businessId = params.id as string

  const [business, setBusiness] = useState<Business | null>(null)
  const [staff, setStaff] = useState<Staff[]>([])
  const [services, setServices] = useState<Service[]>([])
  const [allStaff, setAllStaff] = useState<Staff[]>([])
  const [allServices, setAllServices] = useState<Service[]>([])
  const [loading, setLoading] = useState(true)
  const [activeTab, setActiveTab] = useState<'staff' | 'services'>('staff')
  const [showAssignStaffModal, setShowAssignStaffModal] = useState(false)
  const [showAssignServiceModal, setShowAssignServiceModal] = useState(false)

  useEffect(() => {
    if (businessId) {
      fetchData()
    }
  }, [businessId])

  const fetchData = async () => {
    try {
      setLoading(true)
      const [businessRes, staffRes, servicesRes, allStaffRes, allServicesRes] = await Promise.all([
        api.get(`/admin/businesses/${businessId}`),
        api.get(`/admin/businesses/${businessId}/staff`),
        api.get(`/admin/businesses/${businessId}/services`),
        api.get('/admin/businesses/resources/all-staff'),
        api.get('/admin/businesses/resources/all-services'),
      ])

      setBusiness(businessRes.data)
      setStaff(staffRes.data || [])
      setServices(servicesRes.data || [])
      setAllStaff(allStaffRes.data || [])
      setAllServices(allServicesRes.data || [])
    } catch (error) {
      console.error('Error fetching data:', error)
      alert(t('businesses.loadDataError'))
    } finally {
      setLoading(false)
    }
  }

  const handleAssignStaff = async (staffId: string) => {
    try {
      await api.post(`/admin/businesses/${businessId}/staff/${staffId}`)
      setShowAssignStaffModal(false)
      fetchData()
      alert(t('businesses.assignStaffSuccess'))
    } catch (error: any) {
      alert(error.response?.data?.message || t('businesses.assignStaffError'))
    }
  }

  const handleUnassignStaff = async (staffId: string) => {
    alert(t('businesses.cannotUnassignStaff'))
  }

  const handleAssignService = async (serviceId: string) => {
    try {
      await api.post(`/admin/businesses/${businessId}/services/${serviceId}`)
      setShowAssignServiceModal(false)
      fetchData()
      alert(t('businesses.assignServiceSuccess'))
    } catch (error: any) {
      alert(error.response?.data?.message || t('businesses.assignServiceError'))
    }
  }

  const handleUnassignService = async (serviceId: string) => {
    if (!confirm(t('businesses.unassignConfirm'))) return
    try {
      await api.delete(`/admin/businesses/${businessId}/services/${serviceId}`)
      fetchData()
      alert(t('businesses.unassignServiceSuccess'))
    } catch (error: any) {
      alert(error.response?.data?.message || t('businesses.unassignServiceError'))
    }
  }

  // Filtrar staff y servicios que no están asignados a esta agencia
  const availableStaff = allStaff.filter(
    (s) => !staff.some((assignedStaff) => assignedStaff.id === s.id)
  )
  const availableServices = allServices.filter(
    (s) => !services.some((assignedService) => assignedService.id === s.id)
  )

  if (loading) {
    return (
      <div className="flex items-center justify-center h-64">
        <div className="animate-spin rounded-full h-12 w-12 border-b-2 border-pink-600"></div>
      </div>
    )
  }

  if (!business) {
    return (
      <div className="p-6">
        <div className="text-red-600">{t('businesses.businessNotFound')}</div>
        <button
          onClick={() => router.push('/dashboard/businesses')}
          className="mt-4 text-blue-600 hover:text-blue-900"
        >
          {t('businesses.backToBusinesses')}
        </button>
      </div>
    )
  }

  return (
    <div className="p-6">
      <div className="mb-6">
        <button
          onClick={() => router.push('/dashboard/businesses')}
          className="text-blue-600 hover:text-blue-900 mb-4"
        >
          {t('businesses.backToBusinesses')}
        </button>
        <div className="flex items-center space-x-4">
          {business.logo_url && (
            <img
              src={`http://localhost:3002${business.logo_url}`}
              alt={business.name}
              className="h-16 w-16 rounded-full object-cover"
            />
          )}
          <div>
            <h1 className="text-3xl font-bold text-gray-900">{business.name}</h1>
            <p className="text-gray-600">{business.email}</p>
            <p className="text-sm text-gray-500">{t('businesses.code')} {business.code}</p>
          </div>
        </div>
      </div>

      {/* Tabs */}
      <div className="mb-6 border-b border-gray-200">
        <nav className="-mb-px flex space-x-8">
          <button
            onClick={() => setActiveTab('staff')}
            className={`py-4 px-1 border-b-2 font-medium text-sm ${
              activeTab === 'staff'
                ? 'border-pink-500 text-pink-600'
                : 'border-transparent text-gray-500 hover:text-gray-700 hover:border-gray-300'
            }`}
          >
            {t('businesses.staffTab')} ({staff.length})
          </button>
          <button
            onClick={() => setActiveTab('services')}
            className={`py-4 px-1 border-b-2 font-medium text-sm ${
              activeTab === 'services'
                ? 'border-pink-500 text-pink-600'
                : 'border-transparent text-gray-500 hover:text-gray-700 hover:border-gray-300'
            }`}
          >
            {t('businesses.servicesTab')} ({services.length})
          </button>
        </nav>
      </div>

      {/* Staff Tab */}
      {activeTab === 'staff' && (
        <div>
          <div className="flex justify-between items-center mb-4">
            <h2 className="text-xl font-semibold text-gray-900">{t('businesses.staffTab')}</h2>
            <button
              onClick={() => setShowAssignStaffModal(true)}
              className="bg-gradient-to-r from-pink-500 to-purple-500 text-white px-4 py-2 rounded-lg hover:from-pink-600 hover:to-purple-600 transition-all"
            >
              {t('businesses.assignStaff')}
            </button>
          </div>

          <div className="bg-white rounded-lg shadow overflow-hidden">
            {staff.length === 0 ? (
              <div className="p-8 text-center text-gray-500">
                {t('businesses.noStaffAssigned')}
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
                    <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase">
                      {t('businesses.status')}
                    </th>
                    <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase">
                      {t('common.actions')}
                    </th>
                  </tr>
                </thead>
                <tbody className="bg-white divide-y divide-gray-200">
                  {staff.map((member) => (
                    <tr key={member.id}>
                      <td className="px-6 py-4 whitespace-nowrap text-sm font-medium text-gray-900">
                        {member.name}
                      </td>
                      <td className="px-6 py-4 whitespace-nowrap text-sm text-gray-500">
                        {member.email}
                      </td>
                      <td className="px-6 py-4 whitespace-nowrap text-sm text-gray-500">
                        {member.phone || '-'}
                      </td>
                      <td className="px-6 py-4 whitespace-nowrap">
                        <span
                          className={`px-2 inline-flex text-xs leading-5 font-semibold rounded-full ${
                            member.is_active
                              ? 'bg-green-100 text-green-800'
                              : 'bg-red-100 text-red-800'
                          }`}
                        >
                          {member.is_active ? t('common.active') : t('common.inactive')}
                        </span>
                      </td>
                      <td className="px-6 py-4 whitespace-nowrap text-sm font-medium">
                        <button
                          onClick={() => router.push(`/dashboard/staff`)}
                          className="text-blue-600 hover:text-blue-900"
                          title={t('businesses.manageFromStaffPage')}
                        >
                          {t('businesses.viewDetails')}
                        </button>
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            )}
          </div>
        </div>
      )}

      {/* Services Tab */}
      {activeTab === 'services' && (
        <div>
          <div className="flex justify-between items-center mb-4">
            <h2 className="text-xl font-semibold text-gray-900">{t('businesses.servicesTab')}</h2>
            <button
              onClick={() => setShowAssignServiceModal(true)}
              className="bg-gradient-to-r from-pink-500 to-purple-500 text-white px-4 py-2 rounded-lg hover:from-pink-600 hover:to-purple-600 transition-all"
            >
              {t('businesses.assignService')}
            </button>
          </div>

          <div className="bg-white rounded-lg shadow overflow-hidden">
            {services.length === 0 ? (
              <div className="p-8 text-center text-gray-500">
                {t('businesses.noServicesAssigned')}
              </div>
            ) : (
              <table className="min-w-full divide-y divide-gray-200">
                <thead className="bg-gray-50">
                  <tr>
                    <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase">
                      {t('common.name')}
                    </th>
                    <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase">
                      {t('services.price')}
                    </th>
                    <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase">
                      {t('services.duration')}
                    </th>
                    <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase">
                      {t('services.category')}
                    </th>
                    <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase">
                      {t('businesses.status')}
                    </th>
                    <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase">
                      {t('common.actions')}
                    </th>
                  </tr>
                </thead>
                <tbody className="bg-white divide-y divide-gray-200">
                  {services.map((service) => (
                    <tr key={service.id}>
                      <td className="px-6 py-4">
                        <div className="text-sm font-medium text-gray-900">{service.name}</div>
                        {service.description && (
                          <div className="text-sm text-gray-500">{service.description}</div>
                        )}
                      </td>
                      <td className="px-6 py-4 whitespace-nowrap text-sm text-gray-900">
                        ${typeof service.price === 'number' ? service.price.toFixed(2) : parseFloat(service.price || '0').toFixed(2)}
                      </td>
                      <td className="px-6 py-4 whitespace-nowrap text-sm text-gray-900">
                        {service.duration_min} min
                      </td>
                      <td className="px-6 py-4 whitespace-nowrap text-sm text-gray-900">
                        {service.category || '-'}
                      </td>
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
                      <td className="px-6 py-4 whitespace-nowrap text-sm font-medium">
                        <button
                          onClick={() => handleUnassignService(service.id)}
                          className="text-red-600 hover:text-red-900"
                        >
                          {t('businesses.unassign')}
                        </button>
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            )}
          </div>
        </div>
      )}

      {/* Modal para asignar Staff */}
      {showAssignStaffModal && (
        <div className="fixed inset-0 bg-gray-600 bg-opacity-50 overflow-y-auto h-full w-full z-50">
          <div className="relative top-20 mx-auto p-5 border w-96 shadow-lg rounded-md bg-white">
            <h3 className="text-lg font-medium text-gray-900 mb-4">{t('businesses.assignStaffModal')}</h3>
            <div className="max-h-96 overflow-y-auto">
              {availableStaff.length === 0 ? (
                <p className="text-gray-500">{t('businesses.noStaffAvailable')}</p>
              ) : (
                <div className="space-y-2">
                  {availableStaff.map((member) => (
                    <div
                      key={member.id}
                      className="p-3 border border-gray-200 rounded-lg hover:bg-gray-50 cursor-pointer"
                      onClick={() => handleAssignStaff(member.id)}
                    >
                      <div className="font-medium text-gray-900">{member.name}</div>
                      <div className="text-sm text-gray-500">{member.email}</div>
                      {member.business && (
                        <div className="text-xs text-gray-400">
                          {t('businesses.currentlyIn')} {member.business.name}
                        </div>
                      )}
                    </div>
                  ))}
                </div>
              )}
            </div>
            <div className="mt-4 flex justify-end">
              <button
                onClick={() => setShowAssignStaffModal(false)}
                className="px-4 py-2 bg-gray-200 text-gray-800 rounded-lg hover:bg-gray-300"
              >
                {t('common.cancel')}
              </button>
            </div>
          </div>
        </div>
      )}

      {/* Modal para asignar Servicios */}
      {showAssignServiceModal && (
        <div className="fixed inset-0 bg-gray-600 bg-opacity-50 overflow-y-auto h-full w-full z-50">
          <div className="relative top-20 mx-auto p-5 border w-96 shadow-lg rounded-md bg-white">
            <h3 className="text-lg font-medium text-gray-900 mb-4">{t('businesses.assignServiceModal')}</h3>
            <div className="max-h-96 overflow-y-auto">
              {availableServices.length === 0 ? (
                <p className="text-gray-500">{t('businesses.noServicesAvailable')}</p>
              ) : (
                <div className="space-y-2">
                  {availableServices.map((service) => (
                    <div
                      key={service.id}
                      className="p-3 border border-gray-200 rounded-lg hover:bg-gray-50 cursor-pointer"
                      onClick={() => handleAssignService(service.id)}
                    >
                      <div className="font-medium text-gray-900">{service.name}</div>
                      <div className="text-sm text-gray-500">
                        ${typeof service.price === 'number' ? service.price.toFixed(2) : parseFloat(service.price || '0').toFixed(2)} - {service.duration_min} min
                      </div>
                      {service.business && (
                        <div className="text-xs text-gray-400">
                          {t('businesses.currentlyIn')} {service.business.name}
                        </div>
                      )}
                      {!service.business && (
                        <div className="text-xs text-blue-600">{t('businesses.globalService')}</div>
                      )}
                    </div>
                  ))}
                </div>
              )}
            </div>
            <div className="mt-4 flex justify-end">
              <button
                onClick={() => setShowAssignServiceModal(false)}
                className="px-4 py-2 bg-gray-200 text-gray-800 rounded-lg hover:bg-gray-300"
              >
                {t('common.cancel')}
              </button>
            </div>
          </div>
        </div>
      )}
    </div>
  )
}


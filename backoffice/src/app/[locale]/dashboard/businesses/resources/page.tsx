'use client'

import { useState, useEffect } from 'react'
import { useTranslations } from 'next-intl'
import { useRouter } from 'next/navigation'
import api from '@/lib/api'
import { useAuthStore } from '@/store/authStore'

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
  role?: 'admin' | 'moderator' | 'employee'
  business_id?: string
  business?: Business
  staff_services?: Array<{
    id: string
    service_id: string
    service?: Service
  }>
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

export default function BusinessResourcesPage() {
  const t = useTranslations()
  const router = useRouter()
  const { isSuperAdmin, businessId, isAdmin, isModerator } = useAuthStore()
  const isCurrentUserSuperAdmin = isSuperAdmin()
  const isCurrentUserAdmin = isAdmin() && !isCurrentUserSuperAdmin
  const isCurrentUserModerator = isModerator()
  const [businesses, setBusinesses] = useState<Business[]>([])
  const [selectedBusiness, setSelectedBusiness] = useState<Business | null>(null)
  const [userBusiness, setUserBusiness] = useState<Business | null>(null)
  const [staff, setStaff] = useState<Staff[]>([])
  const [services, setServices] = useState<Service[]>([]) // Servicios asignados a la agencia (para el tab de Servicios)
  const [allStaff, setAllStaff] = useState<Staff[]>([])
  const [allServices, setAllServices] = useState<Service[]>([]) // Todos los servicios disponibles
  const [agencyServices, setAgencyServices] = useState<Service[]>([]) // Todos los servicios de la agencia (para vincular a trabajadores)
  const [loading, setLoading] = useState(true)
  const [activeTab, setActiveTab] = useState<'staff' | 'services' | 'staff-services'>(() => {
    // Si es admin o moderator, empezar en 'staff-services', si es super admin en 'services'
    return (isCurrentUserAdmin || isCurrentUserModerator) ? 'staff-services' : 'services'
  })
  const [showAssignStaffModal, setShowAssignStaffModal] = useState(false)
  const [showAssignServiceModal, setShowAssignServiceModal] = useState(false)
  const [selectedStaffForServices, setSelectedStaffForServices] = useState<Staff | null>(null)
  const [showAssignServiceToStaffModal, setShowAssignServiceToStaffModal] = useState(false)

  useEffect(() => {
    if (isCurrentUserSuperAdmin) {
      fetchBusinesses()
      fetchAllResources()
    } else if (isCurrentUserAdmin || isCurrentUserModerator) {
      // Si es admin o moderator, obtener su agencia y cargar recursos
      fetchUserBusiness()
    }
  }, [])

  useEffect(() => {
    if (selectedBusiness) {
      fetchBusinessResources()
    }
  }, [selectedBusiness])

  useEffect(() => {
    if (userBusiness) {
      setSelectedBusiness(userBusiness)
      fetchBusinessResources()
      fetchAllResources()
    }
  }, [userBusiness])

  const fetchBusinesses = async () => {
    try {
      const response = await api.get('/admin/businesses')
      setBusinesses(Array.isArray(response.data) ? response.data : response.data.data || [])
    } catch (error) {
      console.error('Error fetching businesses:', error)
      alert(t('businesses.loadBusinessesError'))
    } finally {
      setLoading(false)
    }
  }

  const fetchUserBusiness = async () => {
    try {
      setLoading(true)
      // Obtener la información del usuario actual para saber su business_id
      const userResponse = await api.get('/auth/me')
      const userBusinessId = userResponse.data?.business_id || businessId
      
      if (userBusinessId) {
        // Obtener la información de la agencia del usuario desde el endpoint de staff
        // que ya incluye la relación con business cuando es super_admin
        try {
          const staffResponse = await api.get('/staff')
          const staffList = Array.isArray(staffResponse.data) ? staffResponse.data : []
          
          // Buscar un empleado de la misma agencia para obtener la info de business
          const staffWithBusiness = staffList.find((s: any) => s.business)
          if (staffWithBusiness?.business) {
            setUserBusiness(staffWithBusiness.business)
            setSelectedBusiness(staffWithBusiness.business)
          } else {
            // Si no hay empleados con business, obtener info básica desde auth/me
            // El endpoint /auth/me devuelve el usuario pero no la business completa
            // Usaremos el business_id para crear un objeto básico
            const business = { 
              id: userBusinessId, 
              name: userResponse.data?.business?.name || 'Mi Agencia', 
              code: userResponse.data?.business?.code || '',
              email: userResponse.data?.business?.email || '',
            }
            setUserBusiness(business)
            setSelectedBusiness(business)
          }
        } catch (error) {
          // Si falla, crear objeto básico con el business_id
          const business = { 
            id: userBusinessId, 
            name: 'Mi Agencia', 
            code: '',
            email: '',
          }
          setUserBusiness(business)
          setSelectedBusiness(business)
        }
      } else {
        alert('No se pudo determinar la agencia del usuario')
      }
    } catch (error) {
      console.error('Error fetching user business:', error)
      // Si falla, intentar usar el businessId del store
      if (businessId) {
        const business = { 
          id: businessId, 
          name: 'Mi Agencia', 
          code: '',
          email: '',
        }
        setUserBusiness(business)
        setSelectedBusiness(business)
      } else {
        alert(t('businesses.loadBusinessError'))
      }
    } finally {
      setLoading(false)
    }
  }

  const fetchAllResources = async () => {
    try {
      if (isCurrentUserSuperAdmin) {
        // Super admin puede ver todos los recursos
        const [allStaffRes, allServicesRes] = await Promise.all([
          api.get('/admin/businesses/resources/all-staff'),
          api.get('/admin/businesses/resources/all-services'),
        ])
        setAllStaff(allStaffRes.data || [])
        setAllServices(allServicesRes.data || [])
      } else {
        // Admin: obtener servicios disponibles para asignar (servicios globales o de otras agencias)
        try {
          // Obtener todos los servicios del sistema para ver cuáles están disponibles
          const allServicesRes = await api.get('/services')
          const allServices = Array.isArray(allServicesRes.data) ? allServicesRes.data : []
          
          // Servicios disponibles: servicios globales (business_id null) o servicios de otras agencias
          // No incluir servicios que ya están asignados a esta agencia
          const availableServices = allServices.filter((s: Service) => {
            // Servicios globales (sin business_id) o servicios de otras agencias
            return !s.business_id || (s.business_id !== selectedBusiness?.id)
          })
          
          setAllStaff([]) // Admin no puede asignar staff desde aquí
          setAllServices(availableServices)
        } catch (error) {
          console.error('Error fetching available resources:', error)
        }
      }
    } catch (error) {
      console.error('Error fetching resources:', error)
    }
  }

  const fetchBusinessResources = async () => {
    if (!selectedBusiness) return

    try {
      if (isCurrentUserSuperAdmin) {
        // Super admin usa endpoints específicos de admin que devuelven solo recursos asignados
        const [staffRes, servicesRes] = await Promise.all([
          api.get(`/admin/businesses/${selectedBusiness.id}/staff`),
          api.get(`/admin/businesses/${selectedBusiness.id}/services`),
        ])
        const staffList = Array.isArray(staffRes.data) ? staffRes.data : []
        
        // Filtrar solo trabajadores con rol 'employee' (los demás no se les asocian servicios)
        const employeeStaffList = staffList.filter((s: Staff) => {
          return s.role === 'employee' || !s.role // Si no tiene rol definido, asumir que es employee
        })
        
        // Cargar servicios asignados a cada trabajador (igual que para admin/moderator)
        const staffWithServices = await Promise.all(
          employeeStaffList.map(async (s: Staff) => {
            try {
              const servicesResponse = await api.get(`/staff/${s.id}/services`)
              const staffServices = Array.isArray(servicesResponse.data) ? servicesResponse.data : []
              return {
                ...s,
                staff_services: staffServices,
              }
            } catch (error) {
              console.error(`Error fetching services for staff ${s.id}:`, error)
              return { ...s, staff_services: [] }
            }
          })
        )
        setStaff(staffWithServices)
        
        const servicesList = servicesRes.data || []
        setServices(servicesList)
        // Para super admin, también cargar todos los servicios de la agencia
        setAgencyServices(servicesList)
      } else {
        // Admin y moderator: obtener trabajadores y servicios asignados a su agencia
        const [staffRes, servicesRes] = await Promise.all([
          api.get('/staff'),
          api.get('/services'),
        ])
        const staffList = Array.isArray(staffRes.data) ? staffRes.data : []
        
        // Filtrar solo trabajadores de la agencia del usuario (medida de seguridad adicional)
        // Y solo mostrar trabajadores con rol 'employee' (los demás no se les asocian servicios)
        const agencyStaffList = staffList.filter((s: Staff) => {
          // Asegurar que el trabajador pertenezca a la agencia del usuario
          const belongsToAgency = s.business_id === selectedBusiness?.id || s.business?.id === selectedBusiness?.id
          // Solo mostrar empleados (no admin ni moderator)
          const isEmployee = s.role === 'employee' || !s.role // Si no tiene rol definido, asumir que es employee
          return belongsToAgency && isEmployee
        })
        
        // Cargar servicios asignados a cada trabajador
        const staffWithServices = await Promise.all(
          agencyStaffList.map(async (s: Staff) => {
            try {
              const servicesResponse = await api.get(`/staff/${s.id}/services`)
              // El backend ahora devuelve objetos StaffService completos con relación service
              const staffServices = Array.isArray(servicesResponse.data) ? servicesResponse.data : []
              return {
                ...s,
                staff_services: staffServices,
              }
            } catch (error) {
              console.error(`Error fetching services for staff ${s.id}:`, error)
              return { ...s, staff_services: [] }
            }
          })
        )
        setStaff(staffWithServices)
        // Obtener TODOS los servicios (incluye servicios globales y de la agencia)
        const allServicesList = Array.isArray(servicesRes.data) ? servicesRes.data : []
        console.log('=== DEBUG: Servicios de la Agencia ===')
        console.log('Total servicios recibidos:', allServicesList.length)
        console.log('Business ID de la agencia:', selectedBusiness.id)
        console.log('Todos los servicios:', allServicesList.map((s: Service) => ({
          id: s.id,
          name: s.name,
          business_id: s.business_id,
          matches: s.business_id === selectedBusiness.id
        })))
        
        // Servicios de la agencia: los que tienen business_id de esta agencia (para el tab de Servicios)
        const assignedServices = allServicesList.filter((s: Service) => {
          const matches = s.business_id === selectedBusiness.id
          if (!matches) {
            console.log(`❌ Servicio "${s.name}" NO coincide: business_id=${s.business_id}, esperado=${selectedBusiness.id}`)
          } else {
            console.log(`✅ Servicio "${s.name}" SÍ coincide`)
          }
          return matches
        })
        console.log('Servicios asignados a la agencia:', assignedServices.length, assignedServices.map((s: Service) => s.name))
        setServices(assignedServices)
        
        // TODOS los servicios de la agencia (para vincular a trabajadores)
        // Esto incluye servicios creados directamente desde la página de Servicios
        const agencyServicesList = allServicesList.filter((s: Service) => s.business_id === selectedBusiness.id)
        console.log('Servicios de la agencia para vincular:', agencyServicesList.length)
        setAgencyServices(agencyServicesList)
        
        // Si no hay servicios, mostrar información detallada
        if (agencyServicesList.length === 0) {
          console.warn('⚠️ No se encontraron servicios para esta agencia')
          console.warn('Servicios disponibles:', allServicesList.map((s: Service) => ({
            name: s.name,
            business_id: s.business_id,
            is_global: s.business_id === null
          })))
          console.warn('💡 Solución: Los servicios deben crearse con el business_id de tu agencia')
          console.warn('💡 O usa el botón "+ Asignar Servicio" para asignar servicios globales a tu agencia')
        }
      }
    } catch (error) {
      console.error('Error fetching business resources:', error)
      alert(t('businesses.loadResourcesError'))
    }
  }

  const handleAssignStaff = async (staffId: string) => {
    if (!selectedBusiness) return

    try {
      if (isCurrentUserSuperAdmin) {
        await api.post(`/admin/businesses/${selectedBusiness.id}/staff/${staffId}`)
      } else {
        // Para admin, no se puede asignar staff desde aquí, deben crearlo desde /staff
        alert('Para agregar empleados, usa la sección "Empleados" del menú')
        return
      }
      setShowAssignStaffModal(false)
      fetchBusinessResources()
      fetchAllResources()
      alert('Trabajador asignado exitosamente')
    } catch (error: any) {
      alert(error.response?.data?.message || t('businesses.assignStaffError'))
    }
  }


  const handleUnassignStaff = async (staffId: string) => {
    if (!selectedBusiness) return

    if (!confirm('¿Estás seguro de eliminar este trabajador de la agencia?')) return
    try {
      await api.delete(`/admin/businesses/${selectedBusiness.id}/staff/${staffId}`)
      fetchBusinessResources()
      fetchAllResources()
      alert('Trabajador eliminado exitosamente')
    } catch (error: any) {
      console.error('Error unassigning staff:', error)
      const errorMessage = error.response?.data?.message || error.response?.data?.error || t('businesses.removeStaffError')
      alert(errorMessage)
    }
  }

  const handleUnassignService = async (serviceId: string) => {
    if (!selectedBusiness) return

    if (!confirm('¿Estás seguro de desasignar este servicio?')) return
    try {
      if (isCurrentUserSuperAdmin) {
        await api.delete(`/admin/businesses/${selectedBusiness.id}/services/${serviceId}`)
      } else {
        // Para admin, desasignar servicio estableciendo business_id a null
        await api.patch(`/services/${serviceId}`, { business_id: null })
      }
      fetchBusinessResources()
      fetchAllResources()
      alert('Servicio desasignado exitosamente')
    } catch (error: any) {
      console.error('Error unassigning service:', error)
      const errorMessage = error.response?.data?.message || error.response?.data?.error || t('businesses.unassignServiceError')
      alert(errorMessage)
    }
  }

  const handleAssignService = async (serviceId: string) => {
    if (!selectedBusiness) return

    try {
      if (isCurrentUserSuperAdmin) {
        await api.post(`/admin/businesses/${selectedBusiness.id}/services/${serviceId}`)
      } else {
        // Para admin y moderator, asignar servicio actualizando su business_id
        // Convertir a string si es necesario
        const businessIdValue = selectedBusiness.id
        await api.patch(`/services/${serviceId}`, { business_id: businessIdValue })
      }
      setShowAssignServiceModal(false)
      fetchBusinessResources()
      fetchAllResources()
      alert('Servicio asignado exitosamente')
    } catch (error: any) {
      console.error('Error assigning service:', error)
      console.error('Error response:', error.response?.data)
      
      let errorMessage = t('businesses.assignServiceError')
      
      if (error.response?.data) {
        const data = error.response.data
        
        // Manejar errores de validación de NestJS
        if (data.message && Array.isArray(data.message)) {
          errorMessage = data.message.map((m: string) => {
            if (typeof m === 'string') return m
            return Object.values(m).join(', ')
          }).join('\n')
        } else if (data.message) {
          errorMessage = data.message
        } else if (data.error) {
          if (typeof data.error === 'string') {
            errorMessage = data.error
          } else if (data.error.message) {
            errorMessage = data.error.message
          }
        }
      }
      
      alert(`Error: ${errorMessage}`)
    }
  }

  const handleAssignServiceToStaff = async (serviceId: string) => {
    if (!selectedStaffForServices || !selectedBusiness) return

    try {
      await api.post(`/staff/${selectedStaffForServices.id}/services/${serviceId}`)
      setShowAssignServiceToStaffModal(false)
      setSelectedStaffForServices(null)
      await fetchBusinessResources() // Recargar para ver los servicios actualizados
      alert('Servicio vinculado al trabajador exitosamente')
    } catch (error: any) {
      console.error('Error assigning service to staff:', error)
      const errorMessage = error.response?.data?.message || t('businesses.linkServiceError')
      alert(errorMessage)
    }
  }

  const handleUnassignServiceFromStaff = async (serviceId: string) => {
    if (!selectedBusiness) return

    if (!confirm('¿Estás seguro de desvincular este servicio del trabajador?')) return

    try {
      // Buscar el trabajador que tiene este servicio
      const staffMember = staff.find((s) => {
        const staffServices = s.staff_services || []
        return staffServices.some((ss: any) => {
          if (ss.service_id === serviceId) return true
          if (ss.service?.id === serviceId) return true
          if (ss.id === serviceId && ss.name) return true
          return false
        })
      })

      if (!staffMember) {
        alert('No se encontró el trabajador asociado a este servicio')
        return
      }

      await api.delete(`/staff/${staffMember.id}/services/${serviceId}`)
      await fetchBusinessResources() // Recargar para ver los servicios actualizados
      alert('Servicio desvinculado del trabajador exitosamente')
    } catch (error: any) {
      console.error('Error unassigning service from staff:', error)
      const errorMessage = error.response?.data?.message || t('businesses.unlinkServiceError')
      alert(errorMessage)
    }
  }

  // Filtrar staff y servicios que no están asignados a la agencia seleccionada
  const availableStaff = isCurrentUserSuperAdmin 
    ? allStaff.filter((s) => !staff.some((assignedStaff) => assignedStaff.id === s.id))
    : [] // Admin y moderator no pueden asignar staff desde aquí, deben crearlo desde /staff
  
  const availableServices = allServices.filter(
    (s) => {
      // Para super admin: servicios no asignados a esta agencia
      if (isCurrentUserSuperAdmin) {
        return !services.some((assignedService) => assignedService.id === s.id)
      } else {
        // Admin y moderator pueden asignar servicios globales (business_id null) o servicios de otras agencias
        // No pueden asignar servicios que ya están en su agencia
        const isAlreadyAssigned = services.some((assignedService) => assignedService.id === s.id)
        const isGlobalOrOtherAgency = !s.business_id || s.business_id !== selectedBusiness?.id
        return !isAlreadyAssigned && isGlobalOrOtherAgency
      }
    }
  )

  // Servicios disponibles para vincular a un trabajador (servicios de la agencia que no están ya vinculados)
  const availableServicesForStaff = selectedStaffForServices && selectedBusiness
    ? agencyServices.filter((s) => {
        const staffServices = selectedStaffForServices.staff_services || []
        console.log('Checking service:', s.name, 'for staff:', selectedStaffForServices.name)
        console.log('Staff services:', staffServices)
        // Verificar si el servicio ya está vinculado
        const isAlreadyLinked = staffServices.some((ss: any) => {
          // ss puede ser un objeto StaffService con service_id o service.id, o directamente un Service
          if (ss.service_id) {
            const linked = ss.service_id === s.id
            if (linked) console.log('Service already linked via service_id')
            return linked
          }
          if (ss.service?.id) {
            const linked = ss.service.id === s.id
            if (linked) console.log('Service already linked via service.id')
            return linked
          }
          if (ss.id && !ss.service_id && !ss.service && ss.name) {
            // Si es directamente un Service
            const linked = ss.id === s.id
            if (linked) console.log('Service already linked (direct Service object)')
            return linked
          }
          return false
        })
        const available = !isAlreadyLinked
        if (!available) console.log('Service', s.name, 'is already linked')
        return available
      })
    : []
  
  console.log('Available services for staff:', availableServicesForStaff.length, availableServicesForStaff.map(s => s.name))

  if (loading) {
    return (
      <div className="flex items-center justify-center h-64">
        <div className="animate-spin rounded-full h-12 w-12 border-b-2 border-pink-600"></div>
      </div>
    )
  }

  return (
    <div className="p-6">
      <div className="mb-6">
        <h1 className="text-3xl font-bold text-gray-900 mb-2">Gestión de Recursos de Agencias</h1>
        <p className="text-gray-600">Asigna trabajadores y servicios a las agencias</p>
      </div>

      {/* Selector de Agencia - Solo para super admin */}
      {isCurrentUserSuperAdmin && (
        <div className="bg-white rounded-lg shadow p-6 mb-6">
          <label className="block text-sm font-medium text-gray-700 mb-2">
            Seleccionar Agencia
          </label>
          <select
            value={selectedBusiness?.id || ''}
            onChange={(e) => {
              const business = businesses.find((b) => b.id === e.target.value)
              setSelectedBusiness(business || null)
              setStaff([])
              setServices([])
            }}
            className="mt-1 block w-full md:w-1/2 px-3 py-2 border border-gray-300 rounded-md shadow-sm bg-white text-gray-900 focus:outline-none focus:ring-2 focus:ring-pink-500 focus:border-pink-500"
          >
            <option value="">-- Selecciona una agencia --</option>
            {businesses.map((business) => (
              <option key={business.id} value={business.id}>
                {business.name} ({business.code})
              </option>
            ))}
          </select>
        </div>
      )}

      {selectedBusiness && (
        <>
          {/* Información de la Agencia */}
          <div className="bg-white rounded-lg shadow p-6 mb-6">
            <div className="flex items-center space-x-4">
              {selectedBusiness.logo_url && (
                <img
                  src={`http://localhost:3000${selectedBusiness.logo_url}`}
                  alt={selectedBusiness.name}
                  className="h-16 w-16 rounded-full object-cover"
                />
              )}
              <div>
                <h2 className="text-2xl font-semibold text-gray-900">{selectedBusiness.name}</h2>
                <p className="text-gray-600">{selectedBusiness.email}</p>
                <p className="text-sm text-gray-500">Código: {selectedBusiness.code}</p>
              </div>
            </div>
          </div>

          {/* Tabs */}
          <div className="mb-6 border-b border-gray-200">
            <nav className="-mb-px flex space-x-8">
              {(isCurrentUserAdmin || isCurrentUserModerator || isCurrentUserSuperAdmin) && (
                <button
                  onClick={() => setActiveTab('staff-services')}
                  className={`py-4 px-1 border-b-2 font-medium text-sm ${
                    activeTab === 'staff-services'
                      ? 'border-pink-500 text-pink-600'
                      : 'border-transparent text-gray-500 hover:text-gray-700 hover:border-gray-300'
                  }`}
                >
                  Servicios por Trabajador
                </button>
              )}
              <button
                onClick={() => setActiveTab('services')}
                className={`py-4 px-1 border-b-2 font-medium text-sm ${
                  activeTab === 'services'
                    ? 'border-pink-500 text-pink-600'
                    : 'border-transparent text-gray-500 hover:text-gray-700 hover:border-gray-300'
                }`}
              >
                Servicios ({services.length})
              </button>
            </nav>
          </div>

          {/* Staff Tab - Solo para super admin */}
          {false && isCurrentUserSuperAdmin && activeTab === 'staff' && (
            <div>
              <div className="flex justify-between items-center mb-4">
                <h2 className="text-xl font-semibold text-gray-900">Trabajadores</h2>
                {isCurrentUserSuperAdmin && (
                  <button
                    onClick={() => setShowAssignStaffModal(true)}
                    className="bg-gradient-to-r from-pink-500 to-purple-500 text-white px-4 py-2 rounded-lg hover:from-pink-600 hover:to-purple-600 transition-all"
                  >
                    + Asignar Trabajador
                  </button>
                )}
                {!isCurrentUserSuperAdmin && (
                  <button
                    onClick={() => router.push('/dashboard/staff')}
                    className="bg-gradient-to-r from-pink-500 to-purple-500 text-white px-4 py-2 rounded-lg hover:from-pink-600 hover:to-purple-600 transition-all"
                  >
                    Gestionar Empleados
                  </button>
                )}
              </div>

              <div className="bg-white rounded-lg shadow overflow-hidden">
                {staff.length === 0 ? (
                  <div className="p-8 text-center text-gray-500">
                    No hay trabajadores asignados a esta agencia
                  </div>
                ) : (
                  <table className="min-w-full divide-y divide-gray-200">
                    <thead className="bg-gray-50">
                      <tr>
                        <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase">
                          Nombre
                        </th>
                        <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase">
                          Email
                        </th>
                        <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase">
                          Teléfono
                        </th>
                        <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase">
                          Estado
                        </th>
                        {isCurrentUserSuperAdmin && (
                          <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase">
                            Acciones
                          </th>
                        )}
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
                              {member.is_active ? 'Activo' : 'Inactivo'}
                            </span>
                          </td>
                          {isCurrentUserSuperAdmin && (
                            <td className="px-6 py-4 whitespace-nowrap text-sm font-medium">
                              <button
                                onClick={() => handleUnassignStaff(member.id)}
                                className="text-red-600 hover:text-red-900"
                                title="Eliminar trabajador de la agencia"
                              >
                                Eliminar
                              </button>
                            </td>
                          )}
                        </tr>
                      ))}
                    </tbody>
                  </table>
                )}
              </div>
            </div>
          )}

          {/* Staff Services Tab - Para admin, moderator y super admin */}
          {(isCurrentUserAdmin || isCurrentUserModerator || isCurrentUserSuperAdmin) && activeTab === 'staff-services' && (
            <div>
              <div className="mb-4">
                <h2 className="text-xl font-semibold text-gray-900 mb-2">Servicios por Trabajador</h2>
                <p className="text-sm text-gray-600">
                  {isCurrentUserSuperAdmin 
                    ? `Vincula servicios a los trabajadores de ${selectedBusiness?.name || 'la agencia seleccionada'}`
                    : `Vincula servicios a los trabajadores de tu agencia (${staff.length} trabajador${staff.length !== 1 ? 'es' : ''} asociado${staff.length !== 1 ? 's' : ''})`}
                </p>
              </div>

              <div className="bg-white rounded-lg shadow overflow-hidden">
                {staff.length === 0 ? (
                  <div className="p-8 text-center text-gray-500">
                    <p className="text-lg mb-2">No hay trabajadores en esta agencia</p>
                    <p className="text-sm">
                      {isCurrentUserSuperAdmin 
                        ? 'Asigna trabajadores a esta agencia desde el tab "Trabajadores"'
                        : 'Ve a la sección "Empleados" para agregar trabajadores'}
                    </p>
                  </div>
                ) : (
                  <div className="divide-y divide-gray-200">
                    {staff.map((member) => (
                      <div key={member.id} className="p-6">
                        <div className="flex justify-between items-start mb-4">
                          <div>
                            <h3 className="text-lg font-semibold text-gray-900">{member.name}</h3>
                            <p className="text-sm text-gray-500">{member.email}</p>
                          </div>
                          <button
                            onClick={() => {
                              setSelectedStaffForServices(member)
                              setShowAssignServiceToStaffModal(true)
                            }}
                            className="bg-gradient-to-r from-pink-500 to-purple-500 text-white px-4 py-2 rounded-lg hover:from-pink-600 hover:to-purple-600 transition-all text-sm"
                          >
                            + Vincular Servicio
                          </button>
                        </div>
                        
                        <div>
                          <h4 className="text-sm font-medium text-gray-700 mb-2">Servicios asignados:</h4>
                          {member.staff_services && member.staff_services.length > 0 ? (
                            <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-3">
                              {member.staff_services.map((ss: any) => {
                                // ss puede ser un objeto StaffService con relación service, o directamente un Service
                                let service = null
                                if (ss.service) {
                                  // Es un objeto StaffService con relación service
                                  service = ss.service
                                } else if (ss.service_id) {
                                  // Es un objeto StaffService sin relación, buscar en agencyServices
                                  service = agencyServices.find((s: Service) => s.id === ss.service_id) || services.find((s: Service) => s.id === ss.service_id)
                                } else if (ss.id && ss.name) {
                                  // Es directamente un Service
                                  service = ss
                                } else {
                                  // Intentar buscar por id en agencyServices o services
                                  service = agencyServices.find((s: Service) => s.id === ss.id) || services.find((s: Service) => s.id === ss.id)
                                }
                                
                                if (!service) {
                                  console.warn('Service not found for staff service:', ss)
                                  return null
                                }
                                
                                const serviceId = service.id
                                const staffServiceId = ss.id || ss.service_id || serviceId
                                
                                return (
                                  <div
                                    key={staffServiceId}
                                    className="p-3 border border-gray-200 rounded-lg flex justify-between items-center"
                                  >
                                    <div>
                                      <div className="font-medium text-gray-900">{service.name}</div>
                                      <div className="text-sm text-gray-500">
                                        ${typeof service.price === 'number' ? service.price.toFixed(2) : parseFloat(service.price || '0').toFixed(2)} - {service.duration_min} min
                                      </div>
                                    </div>
                                    <button
                                      onClick={() => handleUnassignServiceFromStaff(serviceId)}
                                      className="text-red-600 hover:text-red-900 text-sm ml-2"
                                    >
                                      ✕
                                    </button>
                                  </div>
                                )
                              })}
                            </div>
                          ) : (
                            <p className="text-sm text-gray-500 italic">No tiene servicios asignados</p>
                          )}
                        </div>
                      </div>
                    ))}
                  </div>
                )}
              </div>
            </div>
          )}

          {/* Services Tab */}
          {activeTab === 'services' && (
            <div>
              <div className="flex justify-between items-center mb-4">
                <div>
                  <h2 className="text-xl font-semibold text-gray-900">Servicios</h2>
                  {!isCurrentUserSuperAdmin && (
                    <p className="text-sm text-gray-500 mt-1">
                      Servicios asignados a tu agencia. Los servicios que creas desde la sección "Servicios" aparecen aquí si tienen tu agencia asignada.
                    </p>
                  )}
                </div>
                <button
                  onClick={() => setShowAssignServiceModal(true)}
                  className="bg-gradient-to-r from-pink-500 to-purple-500 text-white px-4 py-2 rounded-lg hover:from-pink-600 hover:to-purple-600 transition-all"
                >
                  + Asignar Servicio
                </button>
              </div>

              <div className="bg-white rounded-lg shadow overflow-hidden">
                {services.length === 0 ? (
                  <div className="p-8 text-center text-gray-500">
                    {!isCurrentUserSuperAdmin ? (
                      <>
                        <p className="text-lg mb-2">No hay servicios asignados a tu agencia</p>
                        <p className="text-sm mb-2">Los servicios que creas desde la sección "Servicios" deberían aparecer aquí si tienen tu agencia asignada.</p>
                        <p className="text-sm mt-2">También puedes usar el botón "+ Asignar Servicio" para asignar servicios globales a tu agencia.</p>
                        <div className="text-xs mt-4 text-gray-400 space-y-1">
                          <p>Total servicios disponibles: {allServices.length}</p>
                          <p>Servicios de tu agencia: {agencyServices.length}</p>
                          <p>Business ID: {selectedBusiness?.id}</p>
                          <p className="text-red-500">Abre la consola del navegador (F12) para ver más detalles de depuración</p>
                        </div>
                      </>
                    ) : (
                      <p className="text-lg">No hay servicios asignados a esta agencia</p>
                    )}
                  </div>
                ) : (
                  <table className="min-w-full divide-y divide-gray-200">
                    <thead className="bg-gray-50">
                      <tr>
                        <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase">
                          Nombre
                        </th>
                        <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase">
                          Precio
                        </th>
                        <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase">
                          Duración
                        </th>
                        <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase">
                          Categoría
                        </th>
                        {isCurrentUserSuperAdmin && (
                          <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase">
                            Agencia
                          </th>
                        )}
                        <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase">
                          Estado
                        </th>
                        <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase">
                          Acciones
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
                                <span className="text-gray-400 italic">Sin agencia</span>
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
                              {service.is_active ? 'Activo' : 'Inactivo'}
                            </span>
                          </td>
                          <td className="px-6 py-4 whitespace-nowrap text-sm font-medium">
                            <button
                              onClick={() => handleUnassignService(service.id)}
                              className="text-red-600 hover:text-red-900"
                            >
                              Desasignar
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
                <h3 className="text-lg font-medium text-gray-900 mb-4">Asignar Trabajador</h3>
                <div className="max-h-96 overflow-y-auto">
                  {availableStaff.length === 0 ? (
                    <p className="text-gray-500">No hay trabajadores disponibles para asignar</p>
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
                              Actualmente en: {member.business.name}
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
                    Cancelar
                  </button>
                </div>
              </div>
            </div>
          )}

          {/* Modal para vincular Servicio a Trabajador */}
          {showAssignServiceToStaffModal && selectedStaffForServices && (
            <div className="fixed inset-0 bg-gray-600 bg-opacity-50 overflow-y-auto h-full w-full z-50">
              <div className="relative top-20 mx-auto p-5 border w-96 shadow-lg rounded-md bg-white">
                <h3 className="text-lg font-medium text-gray-900 mb-4">
                  Vincular Servicio a {selectedStaffForServices.name}
                </h3>
                <div className="max-h-96 overflow-y-auto">
                  {availableServicesForStaff.length === 0 ? (
                    <p className="text-gray-500">No hay servicios disponibles para vincular</p>
                  ) : (
                    <div className="space-y-2">
                      {availableServicesForStaff.map((service) => (
                        <div
                          key={service.id}
                          className="p-3 border border-gray-200 rounded-lg hover:bg-gray-50 cursor-pointer"
                          onClick={() => handleAssignServiceToStaff(service.id)}
                        >
                          <div className="font-medium text-gray-900">{service.name}</div>
                          <div className="text-sm text-gray-500">
                            ${typeof service.price === 'number' ? service.price.toFixed(2) : parseFloat(service.price || '0').toFixed(2)} - {service.duration_min} min
                          </div>
                          {service.category && (
                            <div className="text-xs text-gray-400">{service.category}</div>
                          )}
                        </div>
                      ))}
                    </div>
                  )}
                </div>
                <div className="mt-4 flex justify-end">
                  <button
                    onClick={() => {
                      setShowAssignServiceToStaffModal(false)
                      setSelectedStaffForServices(null)
                    }}
                    className="px-4 py-2 bg-gray-200 text-gray-800 rounded-lg hover:bg-gray-300"
                  >
                    Cancelar
                  </button>
                </div>
              </div>
            </div>
          )}

          {/* Modal para asignar Servicios */}
          {showAssignServiceModal && (
            <div className="fixed inset-0 bg-gray-600 bg-opacity-50 overflow-y-auto h-full w-full z-50">
              <div className="relative top-20 mx-auto p-5 border w-96 shadow-lg rounded-md bg-white">
                <h3 className="text-lg font-medium text-gray-900 mb-4">Asignar Servicio</h3>
                <div className="max-h-96 overflow-y-auto">
                  {availableServices.length === 0 ? (
                    <p className="text-gray-500">No hay servicios disponibles para asignar</p>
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
                              Actualmente en: {service.business.name}
                            </div>
                          )}
                          {!service.business && (
                            <div className="text-xs text-blue-600">Servicio global</div>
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
                    Cancelar
                  </button>
                </div>
              </div>
            </div>
          )}
        </>
      )}

      {!selectedBusiness && (
        <div className="bg-white rounded-lg shadow p-8 text-center text-gray-500">
          Selecciona una agencia para gestionar sus recursos
        </div>
      )}
    </div>
  )
}


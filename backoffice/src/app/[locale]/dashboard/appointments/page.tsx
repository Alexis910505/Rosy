'use client'

import { useEffect, useState } from 'react'
import { useTranslations, useLocale } from 'next-intl'
import { format } from 'date-fns'
import api from '@/lib/api'

interface Appointment {
  id: string
  date: string
  start_time: string
  end_time: string
  status: string
  user: { name: string; phone?: string }
  staff: { name: string }
  total_price: number
}

export default function AppointmentsPage() {
  const t = useTranslations()
  const locale = useLocale()
  const [appointments, setAppointments] = useState<Appointment[]>([])
  const [loading, setLoading] = useState(true)
  const [selectedDate, setSelectedDate] = useState(new Date().toISOString().split('T')[0])

  useEffect(() => {
    fetchAppointments()
  }, [selectedDate])

  const fetchAppointments = async () => {
    try {
      const today = new Date(selectedDate)
      const startDate = new Date(today.setHours(0, 0, 0, 0)).toISOString().split('T')[0]
      const endDate = new Date(today.setHours(23, 59, 59, 999)).toISOString().split('T')[0]

      const response = await api.get('/appointments/calendar', {
        params: {
          start_date: startDate,
          end_date: endDate,
        },
      })
      setAppointments(Array.isArray(response.data) ? response.data : response.data.data || [])
    } catch (error) {
      console.error('Error fetching appointments:', error)
    } finally {
      setLoading(false)
    }
  }

  const updateStatus = async (id: string, status: string) => {
    try {
      await api.patch(`/appointments/${id}/status`, { status })
      fetchAppointments()
    } catch (error) {
      console.error('Error updating status:', error)
    }
  }

  const getStatusColor = (status: string) => {
    switch (status) {
      case 'pending':
        return 'bg-yellow-100 text-yellow-800'
      case 'confirmed':
        return 'bg-blue-100 text-blue-800'
      case 'completed':
        return 'bg-green-100 text-green-800'
      case 'cancelled':
        return 'bg-red-100 text-red-800'
      default:
        return 'bg-gray-100 text-gray-800'
    }
  }

  const getStatusLabel = (status: string) => {
    switch (status) {
      case 'pending':
        return t('appointments.pending')
      case 'confirmed':
        return t('appointments.confirmed')
      case 'completed':
        return t('appointments.completed')
      case 'cancelled':
        return t('appointments.cancelled')
      default:
        return status
    }
  }

  const formatDate = (dateString: string) => {
    const date = new Date(dateString + 'T00:00:00')
    return date.toLocaleDateString(locale === 'es' ? 'es-ES' : 'en-US', {
      weekday: 'long',
      year: 'numeric',
      month: 'long',
      day: 'numeric',
    })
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
      <div className="flex flex-col sm:flex-row justify-between items-start sm:items-center gap-4 mb-6">
        <h1 className="text-3xl font-bold text-gray-900">{t('appointments.title')}</h1>
        <div className="flex flex-col sm:flex-row items-start sm:items-center space-y-2 sm:space-y-0 sm:space-x-3 w-full sm:w-auto">
          <label htmlFor="date-select" className="text-sm font-medium text-gray-700 whitespace-nowrap">
            {t('appointments.selectDate')}
          </label>
          <input
            id="date-select"
            type="date"
            value={selectedDate}
            onChange={(e) => setSelectedDate(e.target.value)}
            className="w-full sm:w-auto block px-4 py-2.5 rounded-md border-2 border-gray-300 shadow-sm bg-white text-gray-900 focus:outline-none focus:ring-2 focus:ring-pink-500 focus:border-pink-500 text-base font-medium cursor-pointer hover:border-pink-300 transition-colors"
            style={{ minWidth: '220px', fontSize: '16px' }}
          />
        </div>
      </div>

      <div className="bg-white rounded-lg shadow overflow-hidden">
        <div className="p-6">
          <h2 className="text-xl font-semibold text-gray-900 mb-4">
            {formatDate(selectedDate)}
          </h2>

          {appointments.length === 0 ? (
            <p className="text-gray-600">{t('appointments.noAppointmentsDay')}</p>
          ) : (
            <div className="space-y-4">
              {appointments.map((appointment) => (
                <div
                  key={appointment.id}
                  className="border border-gray-200 rounded-lg p-4 hover:shadow-md transition-shadow"
                >
                  <div className="flex justify-between items-start">
                    <div className="flex-1">
                      <div className="flex items-center space-x-4 mb-2">
                        <span className="text-lg font-semibold text-gray-900">
                          {appointment.start_time} - {appointment.end_time}
                        </span>
                        <span
                          className={`px-2 py-1 text-xs font-semibold rounded-full ${getStatusColor(
                            appointment.status,
                          )}`}
                        >
                          {getStatusLabel(appointment.status)}
                        </span>
                      </div>
                      <div className="text-sm text-gray-600 space-y-1">
                        <p>
                          <span className="font-medium">{t('appointments.customer')}:</span> {appointment.user?.name || t('customers.notAvailable')}
                        </p>
                        <p>
                          <span className="font-medium">{t('appointments.staff')}:</span> {appointment.staff?.name || t('customers.notAvailable')}
                        </p>
                        <p>
                          <span className="font-medium">{t('appointments.total')}:</span> ${appointment.total_price.toFixed(2)}
                        </p>
                      </div>
                    </div>
                    <div className="flex space-x-2">
                      {appointment.status === 'pending' && (
                        <button
                          onClick={() => updateStatus(appointment.id, 'confirmed')}
                          className="px-3 py-1 bg-blue-600 text-white text-sm rounded hover:bg-blue-700"
                        >
                          {t('appointments.confirm')}
                        </button>
                      )}
                      {appointment.status !== 'completed' && appointment.status !== 'cancelled' && (
                        <button
                          onClick={() => updateStatus(appointment.id, 'completed')}
                          className="px-3 py-1 bg-green-600 text-white text-sm rounded hover:bg-green-700"
                        >
                          {t('appointments.complete')}
                        </button>
                      )}
                      {appointment.status !== 'cancelled' && (
                        <button
                          onClick={() => updateStatus(appointment.id, 'cancelled')}
                          className="px-3 py-1 bg-red-600 text-white text-sm rounded hover:bg-red-700"
                        >
                          {t('appointments.cancel')}
                        </button>
                      )}
                    </div>
                  </div>
                </div>
              ))}
            </div>
          )}
        </div>
      </div>
    </div>
  )
}


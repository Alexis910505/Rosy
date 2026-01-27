'use client'

import { useEffect, useState } from 'react'
import { useTranslations } from 'next-intl'
import api from '@/lib/api'

interface Staff {
  id: string
  name: string
}

interface WorkingHour {
  day_of_week: number
  start_time: string
  end_time: string
  is_active: boolean
}

export default function WorkingHoursPage() {
  const t = useTranslations()
  const [staff, setStaff] = useState<Staff[]>([])
  const [selectedStaff, setSelectedStaff] = useState<string>('')
  const [workingHours, setWorkingHours] = useState<WorkingHour[]>([])
  const [loading, setLoading] = useState(true)

  const DAYS = [
    { value: 0, label: t('workingHours.sunday') },
    { value: 1, label: t('workingHours.monday') },
    { value: 2, label: t('workingHours.tuesday') },
    { value: 3, label: t('workingHours.wednesday') },
    { value: 4, label: t('workingHours.thursday') },
    { value: 5, label: t('workingHours.friday') },
    { value: 6, label: t('workingHours.saturday') },
  ]

  useEffect(() => {
    fetchStaff()
  }, [])

  useEffect(() => {
    if (selectedStaff) {
      fetchWorkingHours()
    }
  }, [selectedStaff])

  const fetchStaff = async () => {
    try {
      const response = await api.get('/staff')
      const staffList = Array.isArray(response.data) ? response.data : response.data.data || []
      setStaff(staffList)
      if (staffList.length > 0) {
        setSelectedStaff(staffList[0].id)
      }
    } catch (error) {
      console.error('Error fetching staff:', error)
    } finally {
      setLoading(false)
    }
  }

  const fetchWorkingHours = async () => {
    try {
      const response = await api.get(`/staff/${selectedStaff}/working-hours`)
      const hours = Array.isArray(response.data) ? response.data : []
      
      // Inicializar todos los días
      const allDays = DAYS.map((day) => {
        const existing = hours.find((h: WorkingHour) => h.day_of_week === day.value)
        return existing || {
          day_of_week: day.value,
          start_time: '09:00',
          end_time: '18:00',
          is_active: false,
        }
      })
      setWorkingHours(allDays)
    } catch (error) {
      console.error('Error fetching working hours:', error)
    }
  }

  const handleSave = async () => {
    try {
      const activeHours = workingHours.filter((h) => h.is_active)
      await api.put(`/staff/${selectedStaff}/working-hours`, activeHours)
      alert(t('workingHours.savedSuccess'))
    } catch (error) {
      console.error('Error saving working hours:', error)
      alert(t('workingHours.saveError'))
    }
  }

  const updateWorkingHour = (dayOfWeek: number, field: string, value: string | boolean) => {
    setWorkingHours((prev) =>
      prev.map((h) =>
        h.day_of_week === dayOfWeek ? { ...h, [field]: value } : h,
      ),
    )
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
        <h1 className="text-3xl font-bold text-gray-900">{t('workingHours.title')}</h1>
        <button
          onClick={handleSave}
          className="bg-pink-600 text-white px-4 py-2 rounded-lg hover:bg-pink-700"
        >
          {t('workingHours.saveChanges')}
        </button>
      </div>

      <div className="mb-6">
        <label className="block text-sm font-medium text-gray-700 mb-2">
          {t('workingHours.selectStaff')}
        </label>
        <select
          value={selectedStaff}
          onChange={(e) => setSelectedStaff(e.target.value)}
          className="border border-gray-300 rounded-lg px-4 py-2 w-64 bg-white text-gray-900 focus:outline-none focus:ring-2 focus:ring-pink-500 focus:border-pink-500"
        >
          {staff.map((s) => (
            <option key={s.id} value={s.id}>
              {s.name}
            </option>
          ))}
        </select>
      </div>

      <div className="bg-white rounded-lg shadow overflow-hidden">
        <table className="min-w-full divide-y divide-gray-200">
          <thead className="bg-gray-50">
            <tr>
              <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase">{t('workingHours.day')}</th>
              <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase">{t('common.active')}</th>
              <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase">{t('workingHours.startTime')}</th>
              <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase">{t('workingHours.endTime')}</th>
            </tr>
          </thead>
          <tbody className="bg-white divide-y divide-gray-200">
            {workingHours.map((hour) => {
              const day = DAYS.find((d) => d.value === hour.day_of_week)
              return (
                <tr key={hour.day_of_week}>
                  <td className="px-6 py-4 whitespace-nowrap text-sm font-medium text-gray-900">
                    {day?.label}
                  </td>
                  <td className="px-6 py-4 whitespace-nowrap">
                    <input
                      type="checkbox"
                      checked={hour.is_active}
                      onChange={(e) =>
                        updateWorkingHour(hour.day_of_week, 'is_active', e.target.checked)
                      }
                      className="rounded border-gray-300 text-pink-600 focus:ring-pink-500"
                    />
                  </td>
                  <td className="px-6 py-4 whitespace-nowrap">
                    <input
                      type="time"
                      value={hour.start_time}
                      onChange={(e) =>
                        updateWorkingHour(hour.day_of_week, 'start_time', e.target.value)
                      }
                      disabled={!hour.is_active}
                      className="border border-gray-300 rounded px-3 py-2 bg-white text-gray-900 disabled:bg-gray-100 disabled:text-gray-500 focus:outline-none focus:ring-2 focus:ring-pink-500 focus:border-pink-500"
                    />
                  </td>
                  <td className="px-6 py-4 whitespace-nowrap">
                    <input
                      type="time"
                      value={hour.end_time}
                      onChange={(e) =>
                        updateWorkingHour(hour.day_of_week, 'end_time', e.target.value)
                      }
                      disabled={!hour.is_active}
                      className="border border-gray-300 rounded px-3 py-2 bg-white text-gray-900 disabled:bg-gray-100 disabled:text-gray-500 focus:outline-none focus:ring-2 focus:ring-pink-500 focus:border-pink-500"
                    />
                  </td>
                </tr>
              )
            })}
          </tbody>
        </table>
      </div>
    </div>
  )
}


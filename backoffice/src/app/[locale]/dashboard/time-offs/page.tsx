'use client'

import { useEffect, useState } from 'react'
import { useTranslations, useLocale } from 'next-intl'
import api from '@/lib/api'

interface Staff {
  id: string
  name: string
}

interface TimeOff {
  id: string
  staff_id: string
  start_date: string
  end_date: string
  start_time?: string
  end_time?: string
  reason: string
  type: string
  staff?: Staff
}

export default function TimeOffsPage() {
  const t = useTranslations()
  const locale = useLocale()
  const [timeOffs, setTimeOffs] = useState<TimeOff[]>([])
  const [staff, setStaff] = useState<Staff[]>([])
  const [loading, setLoading] = useState(true)
  const [showModal, setShowModal] = useState(false)
  const [formData, setFormData] = useState({
    staff_id: '',
    start_date: '',
    end_date: '',
    start_time: '',
    end_time: '',
    reason: '',
    type: 'vacation',
  })

  useEffect(() => {
    fetchData()
  }, [])

  const fetchData = async () => {
    try {
      const [timeOffsRes, staffRes] = await Promise.all([
        api.get('/time-offs'),
        api.get('/staff'),
      ])
      setTimeOffs(Array.isArray(timeOffsRes.data) ? timeOffsRes.data : timeOffsRes.data.data || [])
      setStaff(Array.isArray(staffRes.data) ? staffRes.data : staffRes.data.data || [])
      if (staff.length > 0 && !formData.staff_id) {
        setFormData({ ...formData, staff_id: staff[0]?.id || '' })
      }
    } catch (error) {
      console.error('Error fetching data:', error)
    } finally {
      setLoading(false)
    }
  }

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    try {
      await api.post('/time-offs', formData)
      setShowModal(false)
      resetForm()
      fetchData()
    } catch (error) {
      console.error('Error saving time off:', error)
    }
  }

  const resetForm = () => {
    setFormData({
      staff_id: staff[0]?.id || '',
      start_date: '',
      end_date: '',
      start_time: '',
      end_time: '',
      reason: '',
      type: 'vacation',
    })
  }

  const handleDelete = async (id: string) => {
    if (confirm(t('timeOffs.deleteConfirm'))) {
      try {
        await api.delete(`/time-offs/${id}`)
        fetchData()
      } catch (error) {
        console.error('Error deleting time off:', error)
      }
    }
  }

  const getTypeLabel = (type: string) => {
    switch (type) {
      case 'vacation':
        return t('timeOffs.vacation')
      case 'break':
        return t('timeOffs.break')
      case 'unavailable':
        return t('timeOffs.unavailable')
      default:
        return type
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
        <h1 className="text-3xl font-bold text-gray-900">{t('timeOffs.title')}</h1>
        <button
          onClick={() => {
            resetForm()
            setShowModal(true)
          }}
          className="bg-pink-600 text-white px-4 py-2 rounded-lg hover:bg-pink-700"
        >
          {t('timeOffs.newTimeOff')}
        </button>
      </div>

      <div className="bg-white rounded-lg shadow overflow-hidden">
        <table className="min-w-full divide-y divide-gray-200">
          <thead className="bg-gray-50">
            <tr>
              <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase">{t('appointments.staff')}</th>
              <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase">{t('timeOffs.startDate')}</th>
              <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase">{t('timeOffs.endDate')}</th>
              <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase">{t('timeOffs.type')}</th>
              <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase">{t('timeOffs.reason')}</th>
              <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase">{t('common.actions')}</th>
            </tr>
          </thead>
          <tbody className="bg-white divide-y divide-gray-200">
            {timeOffs.map((timeOff) => (
              <tr key={timeOff.id}>
                <td className="px-6 py-4 whitespace-nowrap text-sm text-gray-900">
                  {timeOff.staff?.name || t('customers.notAvailable')}
                </td>
                <td className="px-6 py-4 whitespace-nowrap text-sm text-gray-900">
                  {new Date(timeOff.start_date).toLocaleDateString(locale === 'es' ? 'es-ES' : 'en-US')}
                  {timeOff.start_time && ` ${timeOff.start_time}`}
                </td>
                <td className="px-6 py-4 whitespace-nowrap text-sm text-gray-900">
                  {new Date(timeOff.end_date).toLocaleDateString(locale === 'es' ? 'es-ES' : 'en-US')}
                  {timeOff.end_time && ` ${timeOff.end_time}`}
                </td>
                <td className="px-6 py-4 whitespace-nowrap text-sm text-gray-900">
                  {getTypeLabel(timeOff.type)}
                </td>
                <td className="px-6 py-4 text-sm text-gray-900">
                  {timeOff.reason || '-'}
                </td>
                <td className="px-6 py-4 whitespace-nowrap text-sm font-medium">
                  <button
                    onClick={() => handleDelete(timeOff.id)}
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
            <h3 className="text-lg font-bold text-gray-900 mb-4">{t('timeOffs.createTimeOff')}</h3>
            <form onSubmit={handleSubmit} className="space-y-4">
              <div>
                <label className="block text-sm font-medium text-gray-700">{t('appointments.staff')}</label>
                <select
                  required
                  className="mt-1 block w-full px-3 py-2 rounded-md border border-gray-300 shadow-sm bg-white text-gray-900 focus:outline-none focus:ring-2 focus:ring-pink-500 focus:border-pink-500"
                  value={formData.staff_id}
                  onChange={(e) => setFormData({ ...formData, staff_id: e.target.value })}
                >
                  {staff.map((s) => (
                    <option key={s.id} value={s.id}>
                      {s.name}
                    </option>
                  ))}
                </select>
              </div>
              <div>
                <label className="block text-sm font-medium text-gray-700">{t('timeOffs.startDate')}</label>
                <input
                  type="date"
                  required
                  className="mt-1 block w-full px-3 py-2 rounded-md border border-gray-300 shadow-sm bg-white text-gray-900 focus:outline-none focus:ring-2 focus:ring-pink-500 focus:border-pink-500"
                  value={formData.start_date}
                  onChange={(e) => setFormData({ ...formData, start_date: e.target.value })}
                />
              </div>
              <div>
                <label className="block text-sm font-medium text-gray-700">{t('timeOffs.endDate')}</label>
                <input
                  type="date"
                  required
                  className="mt-1 block w-full px-3 py-2 rounded-md border border-gray-300 shadow-sm bg-white text-gray-900 focus:outline-none focus:ring-2 focus:ring-pink-500 focus:border-pink-500"
                  value={formData.end_date}
                  onChange={(e) => setFormData({ ...formData, end_date: e.target.value })}
                />
              </div>
              <div>
                <label className="block text-sm font-medium text-gray-700">{t('timeOffs.startTime')}</label>
                <input
                  type="time"
                  className="mt-1 block w-full px-3 py-2 rounded-md border border-gray-300 shadow-sm bg-white text-gray-900 focus:outline-none focus:ring-2 focus:ring-pink-500 focus:border-pink-500"
                  value={formData.start_time}
                  onChange={(e) => setFormData({ ...formData, start_time: e.target.value })}
                />
              </div>
              <div>
                <label className="block text-sm font-medium text-gray-700">{t('timeOffs.endTime')}</label>
                <input
                  type="time"
                  className="mt-1 block w-full px-3 py-2 rounded-md border border-gray-300 shadow-sm bg-white text-gray-900 focus:outline-none focus:ring-2 focus:ring-pink-500 focus:border-pink-500"
                  value={formData.end_time}
                  onChange={(e) => setFormData({ ...formData, end_time: e.target.value })}
                />
              </div>
              <div>
                <label className="block text-sm font-medium text-gray-700">{t('timeOffs.type')}</label>
                <select
                  required
                  className="mt-1 block w-full px-3 py-2 rounded-md border border-gray-300 shadow-sm bg-white text-gray-900 focus:outline-none focus:ring-2 focus:ring-pink-500 focus:border-pink-500"
                  value={formData.type}
                  onChange={(e) => setFormData({ ...formData, type: e.target.value })}
                >
                  <option value="vacation">{t('timeOffs.vacation')}</option>
                  <option value="break">{t('timeOffs.break')}</option>
                  <option value="unavailable">{t('timeOffs.unavailable')}</option>
                </select>
              </div>
              <div>
                <label className="block text-sm font-medium text-gray-700">{t('timeOffs.reason')}</label>
                <textarea
                  className="mt-1 block w-full px-3 py-2 rounded-md border border-gray-300 shadow-sm bg-white text-gray-900 placeholder-gray-400 focus:outline-none focus:ring-2 focus:ring-pink-500 focus:border-pink-500 resize-none"
                  value={formData.reason}
                  onChange={(e) => setFormData({ ...formData, reason: e.target.value })}
                />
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


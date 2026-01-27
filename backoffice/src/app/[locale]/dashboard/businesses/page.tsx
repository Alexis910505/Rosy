'use client'

import { useState, useEffect, useRef } from 'react'
import { useTranslations } from 'next-intl'
import api from '@/lib/api'

interface Business {
  id: string
  name: string
  email: string
  code: string
  phone?: string
  address?: string
  logo_url?: string
  created_at: string
  updated_at: string
}

export default function BusinessesPage() {
  const t = useTranslations()
  const [businesses, setBusinesses] = useState<Business[]>([])
  const [loading, setLoading] = useState(true)
  const [showModal, setShowModal] = useState(false)
  const [editingBusiness, setEditingBusiness] = useState<Business | null>(null)
  const [formData, setFormData] = useState({
    name: '',
    email: '',
    code: '',
    phone: '',
    address: '',
    logo_url: '',
  })
  const [logoFile, setLogoFile] = useState<File | null>(null)
  const [logoPreview, setLogoPreview] = useState<string>('')
  const [uploadingLogo, setUploadingLogo] = useState(false)
  const [codeValidation, setCodeValidation] = useState<{
    checking: boolean
    available: boolean | null
    message: string
  }>({
    checking: false,
    available: null,
    message: '',
  })
  const codeCheckTimeoutRef = useRef<NodeJS.Timeout | null>(null)

  useEffect(() => {
    fetchBusinesses()
  }, [])

  // Limpiar timeout cuando el componente se desmonte
  useEffect(() => {
    return () => {
      if (codeCheckTimeoutRef.current) {
        clearTimeout(codeCheckTimeoutRef.current)
      }
    }
  }, [])

  const fetchBusinesses = async () => {
    try {
      const response = await api.get('/admin/businesses')
      setBusinesses(Array.isArray(response.data) ? response.data : response.data.data || [])
    } catch (error) {
      console.error('Error fetching businesses:', error)
    } finally {
      setLoading(false)
    }
  }

  const handleLogoChange = async (e: React.ChangeEvent<HTMLInputElement>) => {
    const file = e.target.files?.[0]
    if (!file) return

    // Validar tipo de archivo
    if (!file.type.startsWith('image/')) {
      alert(t('businesses.invalidImage'))
      return
    }

    // Validar tamaño (5MB)
    if (file.size > 5 * 1024 * 1024) {
      alert(t('businesses.fileTooLarge'))
      return
    }

    setLogoFile(file)

    // Crear preview
    const reader = new FileReader()
    reader.onloadend = () => {
      setLogoPreview(reader.result as string)
    }
    reader.readAsDataURL(file)

    // Subir archivo inmediatamente
    setUploadingLogo(true)
    try {
      const formDataUpload = new FormData()
      formDataUpload.append('logo', file)

      const response = await api.post('/admin/upload/logo', formDataUpload, {
        headers: {
          'Content-Type': 'multipart/form-data',
        },
      })

      setFormData({ ...formData, logo_url: response.data.logo_url })
    } catch (error: any) {
      alert(error.response?.data?.message || t('businesses.uploadError'))
      setLogoFile(null)
      setLogoPreview('')
    } finally {
      setUploadingLogo(false)
    }
  }

  const checkCodeAvailability = async (code: string) => {
    if (!code || code.trim().length === 0) {
      setCodeValidation({
        checking: false,
        available: null,
        message: '',
      })
      return
    }

    // Si estamos editando y el código no cambió, no verificar
    if (editingBusiness && code === editingBusiness.code) {
      setCodeValidation({
        checking: false,
        available: true,
        message: '',
      })
      return
    }

    setCodeValidation({
      checking: true,
      available: null,
      message: t('businesses.checkingCode'),
    })

    try {
      const response = await api.get(`/admin/businesses/check-code/${encodeURIComponent(code)}`)
      setCodeValidation({
        checking: false,
        available: response.data.available,
        message: response.data.message || '',
      })
    } catch (error: any) {
      setCodeValidation({
        checking: false,
        available: false,
        message: error.response?.data?.message || t('businesses.codeUnavailable'),
      })
    }
  }

  const handleCodeChange = (e: React.ChangeEvent<HTMLInputElement>) => {
    const code = e.target.value.toLowerCase()
    setFormData({ ...formData, code })
    
    // Limpiar timeout anterior si existe
    if (codeCheckTimeoutRef.current) {
      clearTimeout(codeCheckTimeoutRef.current)
    }

    // Verificar disponibilidad después de un pequeño delay (debounce)
    codeCheckTimeoutRef.current = setTimeout(() => {
      checkCodeAvailability(code)
    }, 500)
  }

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    
    // Verificar que el código esté disponible antes de enviar
    if (!codeValidation.available && formData.code) {
      alert(t('businesses.chooseAvailableCode'))
      return
    }

    try {
      if (editingBusiness) {
        await api.patch(`/admin/businesses/${editingBusiness.id}`, formData)
      } else {
        await api.post('/admin/businesses', formData)
      }
      setShowModal(false)
      resetForm()
      fetchBusinesses()
    } catch (error: any) {
      const errorMessage = error.response?.data?.message || t('businesses.saveError')
      alert(errorMessage)
      
      // Si el error es por código duplicado, actualizar validación
      if (errorMessage.includes('código')) {
        setCodeValidation({
          checking: false,
          available: false,
          message: errorMessage,
        })
      }
    }
  }

  const handleEdit = (business: Business) => {
    setEditingBusiness(business)
    setFormData({
      name: business.name,
      email: business.email,
      code: business.code,
      phone: business.phone || '',
      address: business.address || '',
      logo_url: business.logo_url || '',
    })
    setLogoPreview(business.logo_url || '')
    setLogoFile(null)
    setCodeValidation({
      checking: false,
      available: true,
      message: '',
    })
    setShowModal(true)
  }

  const handleDelete = async (id: string) => {
    if (!confirm(t('businesses.deleteConfirm'))) return

    try {
      await api.delete(`/admin/businesses/${id}`)
      fetchBusinesses()
    } catch (error: any) {
      alert(error.response?.data?.message || t('businesses.deleteError'))
    }
  }

  const resetForm = () => {
    setFormData({
      name: '',
      email: '',
      code: '',
      phone: '',
      address: '',
      logo_url: '',
    })
    setLogoFile(null)
    setLogoPreview('')
    setEditingBusiness(null)
    setCodeValidation({
      checking: false,
      available: null,
      message: '',
    })
  }

  if (loading) {
    return (
      <div className="flex items-center justify-center h-64">
        <div className="text-gray-500">{t('common.loading')}</div>
      </div>
    )
  }

  return (
    <div className="p-6">
      <div className="flex justify-between items-center mb-6">
        <h1 className="text-3xl font-bold text-gray-900">{t('businesses.title')}</h1>
        <button
          onClick={() => {
            resetForm()
            setShowModal(true)
          }}
          className="bg-gradient-to-r from-pink-500 to-purple-500 text-white px-4 py-2 rounded-lg hover:from-pink-600 hover:to-purple-600 transition-all shadow-lg"
        >
          {t('businesses.newBusiness')}
        </button>
      </div>

      <div className="bg-white rounded-lg shadow overflow-hidden">
        <table className="min-w-full divide-y divide-gray-200">
          <thead className="bg-gray-50">
            <tr>
              <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                {t('common.name')}
              </th>
              <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                {t('businesses.code')}
              </th>
              <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                {t('common.email')}
              </th>
              <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                {t('common.phone')}
              </th>
              <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                {t('common.actions')}
              </th>
            </tr>
          </thead>
          <tbody className="bg-white divide-y divide-gray-200">
            {businesses.map((business) => (
              <tr key={business.id} className="hover:bg-gray-50">
                <td className="px-6 py-4 whitespace-nowrap">
                  <div className="flex items-center">
                    {business.logo_url && (
                      <img
                        src={business.logo_url.startsWith('http') ? business.logo_url : `${process.env.NEXT_PUBLIC_API_URL?.replace('/v1', '') || 'http://localhost:3000'}${business.logo_url}`}
                        alt={business.name}
                        className="h-10 w-10 rounded-full mr-3 object-cover"
                      />
                    )}
                    <div className="text-sm font-medium text-gray-900">{business.name}</div>
                  </div>
                </td>
                <td className="px-6 py-4 whitespace-nowrap">
                  <span className="px-2 py-1 text-xs font-semibold rounded-full bg-pink-100 text-pink-800">
                    {business.code}
                  </span>
                </td>
                <td className="px-6 py-4 whitespace-nowrap text-sm text-gray-500">
                  {business.email}
                </td>
                <td className="px-6 py-4 whitespace-nowrap text-sm text-gray-500">
                  {business.phone || '-'}
                </td>
                    <td className="px-6 py-4 whitespace-nowrap text-sm font-medium space-x-2">
                      <button
                        onClick={() => handleEdit(business)}
                        className="text-pink-600 hover:text-pink-900"
                      >
                        {t('common.edit')}
                      </button>
                      <button
                        onClick={() => handleDelete(business.id)}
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

      {/* Modal */}
      {showModal && (
        <div className="fixed inset-0 bg-gray-600 bg-opacity-50 overflow-y-auto h-full w-full z-50">
          <div className="relative top-20 mx-auto p-5 border w-96 shadow-lg rounded-md bg-white">
            <div className="mt-3">
              <h3 className="text-lg font-medium text-gray-900 mb-4">
                {editingBusiness ? t('businesses.editBusiness') : t('businesses.createBusiness')}
              </h3>
              <form onSubmit={handleSubmit} className="space-y-4">
                <div>
                  <label className="block text-sm font-medium text-gray-700 mb-1">{t('businesses.businessName')}</label>
                  <input
                    type="text"
                    required
                    value={formData.name}
                    onChange={(e) => setFormData({ ...formData, name: e.target.value })}
                    className="mt-1 block w-full px-3 py-2 border border-gray-300 rounded-md shadow-sm bg-white text-gray-900 placeholder-gray-400 focus:outline-none focus:ring-2 focus:ring-pink-500 focus:border-pink-500"
                    placeholder={t('businesses.businessName')}
                  />
                </div>
                <div>
                  <label className="block text-sm font-medium text-gray-700 mb-1">{t('common.email')}</label>
                  <input
                    type="email"
                    required
                    value={formData.email}
                    onChange={(e) => setFormData({ ...formData, email: e.target.value })}
                    className="mt-1 block w-full px-3 py-2 border border-gray-300 rounded-md shadow-sm bg-white text-gray-900 placeholder-gray-400 focus:outline-none focus:ring-2 focus:ring-pink-500 focus:border-pink-500"
                    placeholder={t('businesses.emailPlaceholder')}
                  />
                </div>
                <div>
                  <label className="block text-sm font-medium text-gray-700 mb-1">{t('businesses.code')}</label>
                  <input
                    type="text"
                    required
                    pattern="[a-z0-9-]+"
                    value={formData.code}
                    onChange={handleCodeChange}
                    className={`mt-1 block w-full px-3 py-2 border rounded-md shadow-sm bg-white text-gray-900 placeholder-gray-400 focus:outline-none focus:ring-2 ${
                      codeValidation.checking
                        ? 'border-yellow-300 focus:ring-yellow-500 focus:border-yellow-500'
                        : codeValidation.available === false
                        ? 'border-red-300 focus:ring-red-500 focus:border-red-500'
                        : codeValidation.available === true
                        ? 'border-green-300 focus:ring-green-500 focus:border-green-500'
                        : 'border-gray-300 focus:ring-pink-500 focus:border-pink-500'
                    }`}
                    placeholder={t('businesses.codePlaceholder')}
                  />
                  {codeValidation.checking && (
                    <p className="mt-1 text-xs text-yellow-600 flex items-center">
                      <span className="animate-spin mr-1">⏳</span>
                      {t('businesses.checkingCode')}
                    </p>
                  )}
                  {!codeValidation.checking && codeValidation.message && (
                    <p
                      className={`mt-1 text-xs ${
                        codeValidation.available
                          ? 'text-green-600'
                          : 'text-red-600'
                      }`}
                    >
                      {codeValidation.available ? '✓' : '✗'} {codeValidation.message}
                    </p>
                  )}
                  {!codeValidation.checking && !codeValidation.message && formData.code && (
                    <p className="mt-1 text-xs text-gray-500">{t('businesses.codeHint')}</p>
                  )}
                </div>
                <div>
                  <label className="block text-sm font-medium text-gray-700 mb-1">{t('common.phone')}</label>
                  <input
                    type="tel"
                    value={formData.phone}
                    onChange={(e) => setFormData({ ...formData, phone: e.target.value })}
                    className="mt-1 block w-full px-3 py-2 border border-gray-300 rounded-md shadow-sm bg-white text-gray-900 placeholder-gray-400 focus:outline-none focus:ring-2 focus:ring-pink-500 focus:border-pink-500"
                    placeholder={t('businesses.phonePlaceholder')}
                  />
                </div>
                <div>
                  <label className="block text-sm font-medium text-gray-700 mb-1">{t('businesses.address')}</label>
                  <textarea
                    value={formData.address}
                    onChange={(e) => setFormData({ ...formData, address: e.target.value })}
                    className="mt-1 block w-full px-3 py-2 border border-gray-300 rounded-md shadow-sm bg-white text-gray-900 placeholder-gray-400 focus:outline-none focus:ring-2 focus:ring-pink-500 focus:border-pink-500 resize-none"
                    rows={3}
                    placeholder={t('businesses.address')}
                  />
                </div>
                <div>
                  <label className="block text-sm font-medium text-gray-700 mb-1">{t('businesses.logo')}</label>
                  {(logoPreview || formData.logo_url) && (
                    <div className="mb-3">
                      <img
                        src={logoPreview || (formData.logo_url.startsWith('http') ? formData.logo_url : `${process.env.NEXT_PUBLIC_API_URL?.replace('/v1', '') || 'http://localhost:3000'}${formData.logo_url}`)}
                        alt="Preview del logo"
                        className="h-24 w-24 object-cover rounded-lg border-2 border-gray-200"
                      />
                    </div>
                  )}
                  <input
                    type="file"
                    accept="image/*"
                    onChange={handleLogoChange}
                    disabled={uploadingLogo}
                    className="mt-1 block w-full text-sm text-gray-900 file:mr-4 file:py-2 file:px-4 file:rounded-lg file:border-0 file:text-sm file:font-semibold file:bg-pink-50 file:text-pink-700 hover:file:bg-pink-100 file:cursor-pointer"
                  />
                  {uploadingLogo && (
                    <p className="mt-2 text-sm text-gray-500">{t('businesses.uploadingLogo')}</p>
                  )}
                </div>
                <div className="flex justify-end space-x-3 mt-6">
                  <button
                    type="button"
                    onClick={() => {
                      setShowModal(false)
                      resetForm()
                    }}
                    className="px-4 py-2 bg-gray-200 text-gray-800 rounded-lg hover:bg-gray-300"
                  >
                    {t('common.cancel')}
                  </button>
                  <button
                    type="submit"
                    className="px-4 py-2 bg-gradient-to-r from-pink-500 to-purple-500 text-white rounded-lg hover:from-pink-600 hover:to-purple-600"
                  >
                    {editingBusiness ? t('businesses.update') : t('businesses.create')}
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


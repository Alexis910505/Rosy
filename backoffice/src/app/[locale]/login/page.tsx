'use client'

import { useState } from 'react'
import { useTranslations } from 'next-intl'
import { useRouter } from '@/i18n/routing'
import { useAuthStore } from '@/store/authStore'
import api from '@/lib/api'
import LanguageSelector from '@/components/LanguageSelector'

export default function LoginPage() {
  const t = useTranslations()
  const router = useRouter()
  const { login } = useAuthStore()
  const [email, setEmail] = useState('')
  const [password, setPassword] = useState('')
  const [error, setError] = useState('')
  const [loading, setLoading] = useState(false)
  const [showPassword, setShowPassword] = useState(false)

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    setError('')
    setLoading(true)

    try {
      // Intentar login como usuario (puede ser super_admin o customer)
      let response
      try {
        response = await api.post('/auth/login', {
          email,
          password,
        })
        if (response.data.access_token) {
          const role = response.data.user?.role || 'customer'
          login(
            response.data.access_token,
            response.data.user?.business_id || null,
            role
          )
          router.push('/dashboard')
          return
        }
      } catch (userError: any) {
        console.log('User login failed, trying staff login...', userError.response?.data || userError.message)
        // Si falla, intentar como staff
        try {
          response = await api.post('/auth/staff/login', {
            email,
            password,
          })
          console.log('Staff login response:', response.data)
          
          if (response.data && response.data.access_token) {
            // El rol del staff viene en el token, pero para el store usamos el rol del staff
            const staffRole = response.data.staff?.role || 'employee'
            console.log('Staff login - Role from response:', staffRole)
            console.log('Staff login - Full response:', response.data)
            
            // Verificar que el rol permita acceso al backoffice
            if (staffRole === 'employee') {
              setLoading(false)
              setError(t('auth.employeeNoAccess'))
              return
            }
            
            login(
              response.data.access_token,
              response.data.staff?.business_id || null,
              staffRole // Usar el rol del staff (admin, moderator, employee)
            )
            
            // Verificar que el rol se guardó correctamente
            setTimeout(() => {
              const savedRole = useAuthStore.getState().role
              console.log('Role saved in store:', savedRole)
              console.log('Cookie user_role:', document.cookie.split(';').find(c => c.trim().startsWith('user_role=')))
            }, 100)
            
            router.push('/dashboard')
            return
          } else {
            // No se recibió un token
            throw new Error('No se recibió un token de acceso del servidor')
          }
        } catch (staffError: any) {
          console.error('Staff login also failed:', staffError)
          console.error('Staff error response:', staffError.response?.data)
          // Si ambos fallan, mostrar el error del staff (más específico)
          throw staffError
        }
      }
    } catch (err: any) {
      console.error('=== LOGIN ERROR ===')
      console.error('Error object:', err)
      console.error('Error response:', err.response)
      console.error('Error response data:', err.response?.data)
      console.error('Error message:', err.message)
      console.error('Error status:', err.response?.status)
      
      let errorMessage = t('auth.loginError')
      
      // Intentar extraer el mensaje de error de diferentes formas
      if (err.response?.data) {
        const data = err.response.data
        
        // Manejar diferentes formatos de error
        if (data.message) {
          errorMessage = Array.isArray(data.message) ? data.message.join(', ') : data.message
        } else if (data.error) {
          if (typeof data.error === 'string') {
            errorMessage = data.error
          } else if (data.error.message) {
            errorMessage = Array.isArray(data.error.message) ? data.error.message.join(', ') : data.error.message
          } else {
            errorMessage = JSON.stringify(data.error)
          }
        } else if (data.statusCode === 401) {
          errorMessage = t('auth.invalidCredentials')
        } else if (data.statusCode === 404) {
          errorMessage = t('auth.userNotFound')
        }
      } else if (err.message) {
        errorMessage = err.message
      } else if (err.response?.status === 401) {
        errorMessage = t('auth.invalidCredentials')
      } else if (err.response?.status === 404) {
        errorMessage = t('auth.userNotFound')
      } else if (err.response?.status === 500) {
        errorMessage = t('auth.serverError')
      }
      
      // Asegurarse de que siempre se muestre un error
      if (!errorMessage || errorMessage === t('auth.loginError')) {
        errorMessage = t('auth.invalidCredentials')
      }
      
      console.error('Final error message:', errorMessage)
      setError(errorMessage)
      setLoading(false)
    }
  }

  return (
    <div className="min-h-screen flex items-center justify-center bg-gradient-to-br from-pink-50 via-purple-50 to-white">
      <div className="absolute top-4 right-4">
        <LanguageSelector />
      </div>
      <div className="max-w-md w-full mx-4">
        {/* Logo/Icono decorativo */}
        <div className="flex justify-center mb-8">
          <div className="h-24 w-24 rounded-full bg-gradient-to-br from-pink-400 to-purple-400 flex items-center justify-center shadow-lg shadow-pink-200">
            <svg
              className="w-12 h-12 text-white"
              fill="none"
              stroke="currentColor"
              viewBox="0 0 24 24"
            >
              <path
                strokeLinecap="round"
                strokeLinejoin="round"
                strokeWidth={2}
                d="M9.663 17h4.673M12 3v1m6.364 1.636l-.707.707M21 12h-1M4 12H3m3.343-5.657l-.707-.707m2.828 9.9a5 5 0 117.072 0l-.548.547A3.374 3.374 0 0014 18.469V19a2 2 0 11-4 0v-.531c0-.895-.356-1.754-.988-2.386l-.548-.547z"
              />
            </svg>
          </div>
        </div>

        {/* Card principal */}
        <div className="bg-white rounded-3xl shadow-2xl shadow-pink-100 p-8">
          <div className="text-center mb-8">
            <h2 className="text-4xl font-bold bg-gradient-to-r from-pink-600 to-purple-600 bg-clip-text text-transparent mb-2">
              {t('auth.adminPanel')}
            </h2>
            <p className="text-gray-600 text-sm">
              {t('auth.loginSubtitle')}
            </p>
          </div>

          <form className="space-y-6" onSubmit={handleSubmit}>
            {/* Mensaje de error */}
            {error && (
              <div className="bg-red-50 border-l-4 border-red-400 text-red-700 p-4 rounded-lg flex items-start">
                <svg
                  className="w-5 h-5 mr-2 mt-0.5 flex-shrink-0"
                  fill="currentColor"
                  viewBox="0 0 20 20"
                >
                  <path
                    fillRule="evenodd"
                    d="M10 18a8 8 0 100-16 8 8 0 000 16zM8.707 7.293a1 1 0 00-1.414 1.414L8.586 10l-1.293 1.293a1 1 0 101.414 1.414L10 11.414l1.293 1.293a1 1 0 001.414-1.414L11.414 10l1.293-1.293a1 1 0 00-1.414-1.414L10 8.586 8.707 7.293z"
                    clipRule="evenodd"
                  />
                </svg>
                <span className="text-sm">{error}</span>
              </div>
            )}

            {/* Campo Email */}
            <div>
              <label htmlFor="email" className="block text-sm font-medium text-gray-700 mb-2">
                {t('auth.email')}
              </label>
              <div className="relative">
                <div className="absolute inset-y-0 left-0 pl-4 flex items-center pointer-events-none">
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
                      d="M16 12a4 4 0 10-8 0 4 4 0 008 0zm0 0v1.5a2.5 2.5 0 005 0V12a9 9 0 10-9 9m4.5-1.206a8.959 8.959 0 01-4.5 1.207"
                    />
                  </svg>
                </div>
                <input
                  id="email"
                  name="email"
                  type="email"
                  required
                  className="block w-full pl-12 pr-4 py-3 border border-gray-200 rounded-xl bg-gray-50 text-gray-900 placeholder-gray-400 focus:outline-none focus:ring-2 focus:ring-pink-400 focus:border-transparent transition-all duration-200"
                  placeholder={t('auth.emailPlaceholder')}
                  value={email}
                  onChange={(e) => setEmail(e.target.value)}
                />
              </div>
            </div>

            {/* Campo Contraseña */}
            <div>
              <label htmlFor="password" className="block text-sm font-medium text-gray-700 mb-2">
                {t('auth.password')}
              </label>
              <div className="relative">
                <div className="absolute inset-y-0 left-0 pl-4 flex items-center pointer-events-none">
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
                      d="M12 15v2m-6 4h12a2 2 0 002-2v-6a2 2 0 00-2-2H6a2 2 0 00-2 2v6a2 2 0 002 2zm10-10V7a4 4 0 00-8 0v4h8z"
                    />
                  </svg>
                </div>
                <input
                  id="password"
                  name="password"
                  type={showPassword ? 'text' : 'password'}
                  required
                  className="block w-full pl-12 pr-12 py-3 border border-gray-200 rounded-xl bg-gray-50 text-gray-900 placeholder-gray-400 focus:outline-none focus:ring-2 focus:ring-pink-400 focus:border-transparent transition-all duration-200"
                  placeholder={t('auth.passwordPlaceholder')}
                  value={password}
                  onChange={(e) => setPassword(e.target.value)}
                />
                <button
                  type="button"
                  onClick={() => setShowPassword(!showPassword)}
                  className="absolute inset-y-0 right-0 pr-4 flex items-center text-gray-600 hover:text-pink-500 transition-colors duration-200"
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

            {/* Botón de login */}
            <div>
              <button
                type="submit"
                disabled={loading}
                className="w-full flex justify-center items-center py-3 px-4 border border-transparent rounded-xl text-base font-semibold text-white bg-gradient-to-r from-pink-500 to-purple-500 hover:from-pink-600 hover:to-purple-600 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-pink-500 disabled:opacity-50 disabled:cursor-not-allowed transition-all duration-200 shadow-lg shadow-pink-200 hover:shadow-xl hover:shadow-pink-300 transform hover:-translate-y-0.5"
              >
                {loading ? (
                  <div className="flex items-center">
                    <svg
                      className="animate-spin -ml-1 mr-3 h-5 w-5 text-white"
                      xmlns="http://www.w3.org/2000/svg"
                      fill="none"
                      viewBox="0 0 24 24"
                    >
                      <circle
                        className="opacity-25"
                        cx="12"
                        cy="12"
                        r="10"
                        stroke="currentColor"
                        strokeWidth="4"
                      ></circle>
                      <path
                        className="opacity-75"
                        fill="currentColor"
                        d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"
                      ></path>
                    </svg>
                    {t('auth.loggingIn')}
                  </div>
                ) : (
                  t('auth.login')
                )}
              </button>
            </div>
          </form>
        </div>

        {/* Footer */}
        <p className="text-center text-gray-500 text-sm mt-6">
          © 2024 BeautyStyle - Sistema de Reservas
        </p>
      </div>
    </div>
  )
}


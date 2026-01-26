import { create } from 'zustand'
import Cookies from 'js-cookie'

interface AuthState {
  token: string | null
  businessId: string | null
  role: string | null
  isAuthenticated: boolean
  login: (token: string, businessId: string | null, role: string) => void
  logout: () => void
  isSuperAdmin: () => boolean
  isAdmin: () => boolean
  isModerator: () => boolean
  canAccessBackoffice: () => boolean
}

export const useAuthStore = create<AuthState>((set, get) => {
  const initialRole = Cookies.get('user_role') || null
  console.log('AuthStore initialized - role from cookie:', initialRole)
  
  return {
  token: Cookies.get('auth_token') || null,
  businessId: Cookies.get('business_id') || null,
  role: initialRole,
  isAuthenticated: !!Cookies.get('auth_token'),
  login: (token: string, businessId: string | null, role: string) => {
    console.log('AuthStore.login called with role:', role)
    Cookies.set('auth_token', token)
    if (businessId) {
      Cookies.set('business_id', businessId)
    } else {
      Cookies.remove('business_id')
    }
    Cookies.set('user_role', role)
    console.log('AuthStore.login - Cookie user_role set to:', role)
    console.log('AuthStore.login - Cookie value after set:', Cookies.get('user_role'))
    set({ token, businessId, role, isAuthenticated: true })
    console.log('AuthStore.login - State after set:', get().role)
  },
  logout: () => {
    Cookies.remove('auth_token')
    Cookies.remove('business_id')
    Cookies.remove('user_role')
    set({ token: null, businessId: null, role: null, isAuthenticated: false })
  },
  isSuperAdmin: () => {
    return get().role === 'super_admin'
  },
  isAdmin: () => {
    const role = get().role
    return role === 'admin' || role === 'super_admin'
  },
  isModerator: () => {
    return get().role === 'moderator'
  },
  canAccessBackoffice: () => {
    const role = get().role
    const cookieRole = Cookies.get('user_role')
    console.log('canAccessBackoffice - role from state:', role)
    console.log('canAccessBackoffice - role from cookie:', cookieRole)
    // Solo super_admin, admin y moderator pueden acceder
    // employee NO puede acceder
    const canAccess = role === 'super_admin' || role === 'admin' || role === 'moderator'
    console.log('canAccessBackoffice - canAccess:', canAccess)
    console.log('canAccessBackoffice - role === "moderator":', role === 'moderator')
    console.log('canAccessBackoffice - role === "admin":', role === 'admin')
    console.log('canAccessBackoffice - role === "super_admin":', role === 'super_admin')
    return canAccess
  },
  }
})


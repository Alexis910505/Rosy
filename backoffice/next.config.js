const createNextIntlPlugin = require('next-intl/plugin')

const withNextIntl = createNextIntlPlugin('./src/i18n/request.ts')

/** @type {import('next').NextConfig} */
const nextConfig = {
  reactStrictMode: true,
  // Variables de entorno públicas
  env: {
    NEXT_PUBLIC_API_URL: process.env.NEXT_PUBLIC_API_URL || 'http://localhost:3002/v1',
  },
  // Desactivar export estático para Vercel (solo necesario para GitHub Pages)
  // output: 'export', // NO activar para Vercel
  // Trailing slash desactivado (mejor para Vercel)
  trailingSlash: false,
  // Configuración de imágenes
  images: {
    unoptimized: false,
  },
  // Configuración de headers para CORS si es necesario
  async headers() {
    return [
      {
        source: '/:path*',
        headers: [
          {
            key: 'X-Content-Type-Options',
            value: 'nosniff',
          },
          {
            key: 'X-Frame-Options',
            value: 'DENY',
          },
          {
            key: 'X-XSS-Protection',
            value: '1; mode=block',
          },
        ],
      },
    ]
  },
}

module.exports = withNextIntl(nextConfig)

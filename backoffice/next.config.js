/** @type {import('next').NextConfig} */
const nextConfig = {
  reactStrictMode: true,
  env: {
    NEXT_PUBLIC_API_URL: process.env.NEXT_PUBLIC_API_URL || 'http://localhost:3000/v1',
  },
  // Configuración para export estático (solo para GitHub Pages)
  // output: process.env.NEXT_EXPORT ? 'export' : undefined,
  trailingSlash: false,
  images: {
    unoptimized: false,
  },
}

module.exports = nextConfig


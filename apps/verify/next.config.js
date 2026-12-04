/** @type {import('next').NextConfig} */
const nextConfig = {
  reactStrictMode: true,
  transpilePackages: ['@innovasci/ui', '@innovasci/auth', '@innovasci/schema-types', '@innovasci/config'],
  experimental: {
    optimizePackageImports: ['@innovasci/ui'],
  },
  basePath: '/verify',
  assetPrefix: '/verify/',
  images: {
    domains: ['localhost', 'innovasciopenacademy.com.ng'],
    remotePatterns: [
      { protocol: 'https', hostname: '**.supabase.co' },
      { protocol: 'https', hostname: '**.cloudflarestream.com' },
    ],
  },
  async headers() {
    return [
      {
        source: '/:path*',
        headers: [
          { key: 'X-DNS-Prefetch-Control', value: 'on' },
          { key: 'X-Content-Type-Options', value: 'nosniff' },
          { key: 'Referrer-Policy', value: 'origin-when-cross-origin' },
        ],
      },
    ];
  },
};

module.exports = nextConfig;
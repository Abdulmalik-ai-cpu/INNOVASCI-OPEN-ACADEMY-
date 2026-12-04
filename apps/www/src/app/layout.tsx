import type { Metadata, Viewport } from 'next';
import { Inter, Inter_Display, Lora } from 'next/font/google';
import './styles/globals.css';

// Fonts
const inter = Inter({
  subsets: ['latin'],
  variable: '--font-inter',
  display: 'swap',
  weight: ['400', '500', '600', '700'],
});

const interDisplay = Inter_Display({
  subsets: ['latin'],
  variable: '--font-inter-display',
  display: 'swap',
  weight: ['400', '500', '600', '700'],
});

const lora = Lora({
  subsets: ['latin'],
  variable: '--font-lora',
  display: 'swap',
  weight: ['400', '500', '600', '700'],
});

export const metadata: Metadata = {
  title: {
    default: 'InnovaSci Open Academy',
    template: '%s | InnovaSci Open Academy',
  },
  description: 'Professional career programmes in computational sciences. Learn without limits. Lead without fear.',
  keywords: ['computational sciences', 'professional programmes', 'online learning', 'career development', 'Nigeria'],
  authors: [{ name: 'InnovaSci Open Academy' }],
  creator: 'InnovaSci Open Academy',
  publisher: 'InnovaSci Open Academy',
  robots: 'index, follow',
  openGraph: {
    type: 'website',
    locale: 'en_NG',
    url: 'https://www.innovasciopenacademy.com.ng',
    siteName: 'InnovaSci Open Academy',
    title: 'InnovaSci Open Academy',
    description: 'Professional career programmes in computational sciences.',
    images: [
      {
        url: '/og-image.png',
        width: 1200,
        height: 630,
        alt: 'InnovaSci Open Academy',
      },
    ],
  },
  twitter: {
    card: 'summary_large_image',
    title: 'InnovaSci Open Academy',
    description: 'Professional career programmes in computational sciences.',
    images: ['/og-image.png'],
  },
  verification: {
    google: 'google-site-verification-code',
  },
};

export const viewport: Viewport = {
  themeColor: '#102A72',
  width: 'device-width',
  initialScale: 1,
  maximumScale: 5,
};

export default function RootLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  return (
    <html lang="en" class={`${inter.variable} ${interDisplay.variable} ${lora.variable}`}>
      <head>
        <link rel="preconnect" href="https://fonts.googleapis.com" />
        <link rel="preconnect" href="https://fonts.gstatic.com" crossOrigin="anonymous" />
        <link rel="icon" href="/favicon.ico" sizes="any" />
        <link rel="icon" href="/icon-blue-32.png" sizes="32x32" type="image/png" />
        <link rel="icon" href="/icon-blue-192.png" sizes="192x192" type="image/png" />
        <link rel="apple-touch-icon" href="/icon-blue-180.png" />
        <link rel="manifest" href="/manifest.json" />
      </head>
      <body className="antialiased min-h-screen bg-white text-dark-navy">
        <a href="#main-content" className="skip-link">
          Skip to main content
        </a>
        {children}
      </body>
    </html>
  );
}
import type { Config } from 'tailwindcss';
import { colours, typography, spacing, borderRadius, shadows, motion, breakpoints } from '@innovasci/ui/src/tokens';

const config: Config = {
  content: [
    './src/**/*.{js,ts,jsx,tsx,mdx}',
    '../../packages/ui/src/**/*.{js,ts,jsx,tsx,mdx}',
  ],
  theme: {
    extend: {
      colors: {
        'innovasci': {
          purple: colours.purple,
          blue: colours.blue,
          'deep-blue': colours.deepBlue,
          cyan: colours.cyan,
          'electric-blue': colours.electricBlue,
          white: colours.white,
          'dark-navy': colours.darkNavy,
        },
        primary: colours.deepBlue,
        secondary: colours.purple,
        accent: colours.electricBlue,
        background: colours.white,
        surface: colours.white,
        text: colours.darkNavy,
        'text-muted': 'rgba(16, 42, 114, 0.6)',
        link: colours.deepBlue,
        focus: colours.electricBlue,
        ai: colours.electricBlue,
        success: colours.deepBlue,
        warning: colours.purple,
        error: colours.deepBlue,
        info: colours.blue,
      },
      fontFamily: {
        sans: typography.fontFamily.sans,
        display: typography.fontFamily.display,
        serif: typography.fontFamily.serif,
      },
      fontSize: Object.fromEntries(
        Object.entries(typography.fontSize).map(([key, value]) => [key, [value, { lineHeight: typography.lineHeight.normal }]])
      ),
      fontWeight: typography.fontWeight,
      lineHeight: typography.lineHeight,
      letterSpacing: typography.letterSpacing,
      spacing: Object.fromEntries(
        Object.entries(spacing).map(([key, value]) => [key, value])
      ),
      borderRadius: borderRadius,
      boxShadow: shadows,
      transitionDuration: motion.duration,
      transitionTimingFunction: {
        'ease-out': motion.easing.easeOut,
        'ease-in-out': motion.easing.easeInOut,
      },
      screens: breakpoints,
      maxWidth: {
        ...Object.fromEntries(
          Object.entries(breakpoints).map(([key, value]) => [key, value])
        ),
        container: '1400px',
      },
      zIndex: {
        dropdown: 1000,
        sticky: 1100,
        banner: 1200,
        overlay: 1300,
        modal: 1400,
        popover: 1500,
        toast: 1600,
        tooltip: 1700,
      },
      animation: {
        'fade-in': `fadeIn ${motion.duration.normal} ${motion.easing.easeOut}`,
        'slide-in': `slideIn ${motion.duration.normal} ${motion.easing.easeOut}`,
        'slide-up': `slideUp ${motion.duration.normal} ${motion.easing.easeOut}`,
        'slide-out': `slideOut ${motion.duration.fast} ${motion.easing.easeOut}`,
        'pulse-soft': `pulse ${motion.duration.slow} ${motion.easing.easeInOut} infinite`,
        spin: 'spin 1s linear infinite',
      },
      keyframes: {
        fadeIn: { '0%': { opacity: '0' }, '100%': { opacity: '1' } },
        slideIn: { '0%': { opacity: '0', transform: 'translateX(10px)' }, '100%': { opacity: '1', transform: 'translateX(0)' } },
        slideUp: { '0%': { opacity: '0', transform: 'translateY(10px)' }, '100%': { opacity: '1', transform: 'translateY(0)' } },
        slideOut: { '0%': { opacity: '1', transform: 'translateX(0)' }, '100%': { opacity: '0', transform: 'translateX(10px)' } },
        pulse: { '0%, 100%': { opacity: '1' }, '50%': { opacity: '0.5' } },
        spin: { '0%': { transform: 'rotate(0deg)' }, '100%': { transform: 'rotate(360deg)' } },
      },
    },
  },
  plugins: [],
  corePlugins: {
    preflight: false,
  },
};

export default config;
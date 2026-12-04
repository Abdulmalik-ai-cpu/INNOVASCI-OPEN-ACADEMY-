import type { Config } from 'tailwindcss';

// Design tokens (inline to avoid import issues)
const colours = {
  purple: '#780AFA',
  blue: '#067FF2',
  deepBlue: '#035DF7',
  cyan: '#03C9CA',
  electricBlue: '#3A31F8',
  white: '#FFFFFF',
  darkNavy: '#102A72',
};

const typography = {
  fontFamily: {
    sans: ['Inter', 'system-ui', 'sans-serif'],
    display: ['Lora', 'Georgia', 'serif'],
    serif: ['Lora', 'Georgia', 'serif'],
  },
  fontSize: {
    xs: '0.75rem',
    sm: '0.875rem',
    base: '1rem',
    lg: '1.125rem',
    xl: '1.25rem',
    '2xl': '1.5rem',
    '3xl': '1.875rem',
    '4xl': '2.25rem',
    '5xl': '3rem',
    '6xl': '3.75rem',
  },
  fontWeight: {
    normal: '400',
    medium: '500',
    semibold: '600',
    bold: '700',
  },
  lineHeight: {
    tight: '1.1',
    normal: '1.5',
    relaxed: '1.625',
  },
  letterSpacing: {
    tight: '-0.02em',
    normal: '0',
    wide: '0.02em',
  },
};

const spacing = {
  0: '0',
  1: '0.25rem',
  2: '0.5rem',
  3: '0.75rem',
  4: '1rem',
  5: '1.25rem',
  6: '1.5rem',
  8: '2rem',
  10: '2.5rem',
  12: '3rem',
  16: '4rem',
  20: '5rem',
  24: '6rem',
  32: '8rem',
};

const borderRadius = {
  none: '0',
  sm: '0.25rem',
  DEFAULT: '0.5rem',
  md: '0.75rem',
  lg: '1rem',
  xl: '1.25rem',
  '2xl': '1.75rem',
  full: '9999px',
};

const shadows = {
  none: 'none',
  sm: '0 1px 2px 0 rgba(16, 42, 114, 0.05)',
  DEFAULT: '0 1px 3px 0 rgba(16, 42, 114, 0.1), 0 1px 2px -1px rgba(16, 42, 114, 0.1)',
  md: '0 4px 6px -1px rgba(16, 42, 114, 0.1), 0 2px 4px -2px rgba(16, 42, 114, 0.1)',
  lg: '0 10px 15px -3px rgba(16, 42, 114, 0.1), 0 4px 6px -4px rgba(16, 42, 114, 0.1)',
  xl: '0 20px 25px -5px rgba(16, 42, 114, 0.1), 0 8px 10px -6px rgba(16, 42, 114, 0.1)',
  inner: 'inset 0 2px 4px 0 rgba(16, 42, 114, 0.05)',
  focus: '0 0 0 3px rgba(58, 49, 248, 0.4)',
};

const motion = {
  duration: {
    fast: '150ms',
    normal: '200ms',
    slow: '250ms',
  },
  easing: {
    easeOut: 'cubic-bezier(0.25, 0.46, 0.45, 0.94)',
    easeInOut: 'cubic-bezier(0.4, 0, 0.2, 1)',
  },
};

const breakpoints = {
  sm: '640px',
  md: '768px',
  lg: '1024px',
  xl: '1280px',
  '2xl': '1536px',
};

const config: Config = {
  content: ['./src/**/*.{js,ts,jsx,tsx,mdx}', '../../packages/ui/src/**/*.{js,ts,jsx,tsx,mdx}'],
  theme: {
    extend: {
      colors: {
        innovasci: {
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
        Object.entries(typography.fontSize).map(([key, value]) => [
          key,
          [value, { lineHeight: typography.lineHeight.normal }],
        ])
      ),
      fontWeight: typography.fontWeight,
      lineHeight: typography.lineHeight,
      letterSpacing: typography.letterSpacing,
      spacing: Object.fromEntries(Object.entries(spacing).map(([key, value]) => [key, value])),
      borderRadius: borderRadius,
      boxShadow: shadows,
      transitionDuration: motion.duration,
      transitionTimingFunction: {
        'ease-out': motion.easing.easeOut,
        'ease-in-out': motion.easing.easeInOut,
      },
      screens: breakpoints,
      maxWidth: {
        ...Object.fromEntries(Object.entries(breakpoints).map(([key, value]) => [key, value])),
        container: '1400px',
      },
      zIndex: {
        dropdown: '1000',
        sticky: '1100',
        banner: '1200',
        overlay: '1300',
        modal: '1400',
        popover: '1500',
        toast: '1600',
        tooltip: '1700',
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
        slideIn: {
          '0%': { opacity: '0', transform: 'translateX(10px)' },
          '100%': { opacity: '1', transform: 'translateX(0)' },
        },
        slideUp: {
          '0%': { opacity: '0', transform: 'translateY(10px)' },
          '100%': { opacity: '1', transform: 'translateY(0)' },
        },
        slideOut: {
          '0%': { opacity: '1', transform: 'translateX(0)' },
          '100%': { opacity: '0', transform: 'translateX(10px)' },
        },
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

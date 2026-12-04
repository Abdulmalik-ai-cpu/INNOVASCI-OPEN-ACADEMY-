/**
 * InnovaSci Open Academy Design Tokens - Spacing, Border Radius, Shadows, Motion
 * Source: Master Prompt v1.9 §18A, D98
 */

export const spacing = {
  // Base unit: 4px (0.25rem)
  0: '0',
  1: '0.25rem',  // 4px
  2: '0.5rem',   // 8px
  3: '0.75rem',  // 12px
  4: '1rem',     // 16px
  5: '1.25rem',  // 20px
  6: '1.5rem',   // 24px
  8: '2rem',     // 32px
  10: '2.5rem',  // 40px
  12: '3rem',    // 48px
  16: '4rem',    // 64px
  20: '5rem',    // 80px
  24: '6rem',    // 96px
  32: '8rem',    // 128px
} as const;

export type Spacing = keyof typeof spacing;

// Border radius (12, 20, 28 px as per brand system)
export const borderRadius = {
  none: '0',
  sm: '0.25rem',   // 4px
  DEFAULT: '0.5rem', // 8px
  md: '0.75rem',   // 12px
  lg: '1rem',      // 16px
  xl: '1.25rem',   // 20px
  '2xl': '1.75rem', // 28px
  full: '9999px',
} as const;

export type BorderRadius = keyof typeof borderRadius;

// Shadows
export const shadows = {
  none: 'none',
  sm: '0 1px 2px 0 rgba(16, 42, 114, 0.05)',
  DEFAULT: '0 1px 3px 0 rgba(16, 42, 114, 0.1), 0 1px 2px -1px rgba(16, 42, 114, 0.1)',
  md: '0 4px 6px -1px rgba(16, 42, 114, 0.1), 0 2px 4px -2px rgba(16, 42, 114, 0.1)',
  lg: '0 10px 15px -3px rgba(16, 42, 114, 0.1), 0 4px 6px -4px rgba(16, 42, 114, 0.1)',
  xl: '0 20px 25px -5px rgba(16, 42, 114, 0.1), 0 8px 10px -6px rgba(16, 42, 114, 0.1)',
  inner: 'inset 0 2px 4px 0 rgba(16, 42, 114, 0.05)',
  // Focus ring (Electric Blue)
  focus: '0 0 0 3px rgba(58, 49, 248, 0.4)',
} as const;

export type Shadow = keyof typeof shadows;

// Motion (150-250ms ease-out, reduced-motion switch)
export const motion = {
  duration: {
    fast: '150ms',
    normal: '200ms',
    slow: '250ms',
  },
  easing: {
    easeOut: 'cubic-bezier(0.25, 0.46, 0.45, 0.94)',
    easeInOut: 'cubic-bezier(0.4, 0, 0.2, 1)',
  },
  // Reduced motion: instant (0ms) or very fast
  reducedMotion: {
    duration: '0ms',
    easing: 'linear',
  },
} as const;

export type MotionDuration = keyof typeof motion.duration;
export type MotionEasing = keyof typeof motion.easing;

// Z-index scale
export const zIndex = {
  hide: -1,
  base: 0,
  dropdown: 1000,
  sticky: 1100,
  banner: 1200,
  overlay: 1300,
  modal: 1400,
  popover: 1500,
  toast: 1600,
  tooltip: 1700,
} as const;

export type ZIndex = keyof typeof zIndex;

// Breakpoints (mobile-first)
export const breakpoints = {
  sm: '640px',   // Small tablets
  md: '768px',   // Tablets
  lg: '1024px',  // Laptops
  xl: '1280px',  // Desktops
  '2xl': '1536px', // Large desktops
} as const;

export type Breakpoint = keyof typeof breakpoints;

// Container max widths
export const container = {
  sm: '640px',
  md: '768px',
  lg: '1024px',
  xl: '1280px',
  '2xl': '1400px',
  full: '100%',
} as const;

export type ContainerSize = keyof typeof container;
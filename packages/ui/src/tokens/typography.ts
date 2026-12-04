/**
 * InnovaSci Open Academy Design Tokens - Typography
 * Source: Master Prompt v1.9 §18A, D86, D98
 * Typefaces: Inter (interface/body), Inter Display (headings/names), Lora (certificate names/programme titles)
 * All cover Hausa letters: ɓ, ɗ, ƙ, ƴ
 */

export const typography = {
  // Font families
  fontFamily: {
    sans: ['Inter', 'system-ui', 'sans-serif'],
    display: ['Inter Display', 'Inter', 'system-ui', 'sans-serif'],
    serif: ['Lora', 'Georgia', 'serif'],
  },

  // Font sizes (rem-based, responsive)
  fontSize: {
    xs: '0.75rem', // 12px
    sm: '0.875rem', // 14px
    base: '1rem', // 16px
    lg: '1.125rem', // 18px
    xl: '1.25rem', // 20px
    '2xl': '1.5rem', // 24px
    '3xl': '1.875rem', // 30px
    '4xl': '2.25rem', // 36px
    '5xl': '3rem', // 48px
    '6xl': '3.75rem', // 60px
  },

  // Font weights
  fontWeight: {
    normal: 400,
    medium: 500,
    semibold: 600,
    bold: 700,
  },

  // Line heights
  lineHeight: {
    tight: 1.1,
    snug: 1.375,
    normal: 1.5,
    relaxed: 1.625,
  },

  // Letter spacing
  letterSpacing: {
    tight: '-0.02em',
    normal: '0',
    wide: '0.02em',
  },

  // Text styles (composite tokens)
  styles: {
    // Display styles (Inter Display)
    display: {
      '1': {
        fontFamily: 'display',
        fontSize: '5xl',
        fontWeight: 'bold',
        lineHeight: 'tight',
        letterSpacing: 'tight',
      },
      '2': {
        fontFamily: 'display',
        fontSize: '4xl',
        fontWeight: 'bold',
        lineHeight: 'tight',
        letterSpacing: 'tight',
      },
      '3': {
        fontFamily: 'display',
        fontSize: '3xl',
        fontWeight: 'bold',
        lineHeight: 'snug',
        letterSpacing: 'tight',
      },
    },

    // Heading styles (Inter Display)
    heading: {
      h1: { fontFamily: 'display', fontSize: '4xl', fontWeight: 'bold', lineHeight: 'tight' },
      h2: { fontFamily: 'display', fontSize: '3xl', fontWeight: 'bold', lineHeight: 'snug' },
      h3: { fontFamily: 'display', fontSize: '2xl', fontWeight: 'semibold', lineHeight: 'snug' },
      h4: { fontFamily: 'display', fontSize: 'xl', fontWeight: 'semibold', lineHeight: 'normal' },
      h5: { fontFamily: 'display', fontSize: 'lg', fontWeight: 'semibold', lineHeight: 'normal' },
      h6: { fontFamily: 'display', fontSize: 'base', fontWeight: 'semibold', lineHeight: 'normal' },
    },

    // Body styles (Inter)
    body: {
      lg: { fontFamily: 'sans', fontSize: 'lg', fontWeight: 'normal', lineHeight: 'relaxed' },
      base: { fontFamily: 'sans', fontSize: 'base', fontWeight: 'normal', lineHeight: 'normal' },
      sm: { fontFamily: 'sans', fontSize: 'sm', fontWeight: 'normal', lineHeight: 'normal' },
      xs: { fontFamily: 'sans', fontSize: 'xs', fontWeight: 'normal', lineHeight: 'normal' },
    },

    // Certificate/Programme title styles (Lora)
    certificate: {
      name: { fontFamily: 'serif', fontSize: '3xl', fontWeight: 'normal', lineHeight: 'tight' },
      programme: { fontFamily: 'serif', fontSize: '2xl', fontWeight: 'normal', lineHeight: 'snug' },
      title: { fontFamily: 'serif', fontSize: 'xl', fontWeight: 'normal', lineHeight: 'normal' },
    },

    // UI styles
    ui: {
      label: { fontFamily: 'sans', fontSize: 'sm', fontWeight: 'medium', lineHeight: 'normal' },
      button: {
        fontFamily: 'sans',
        fontSize: 'base',
        fontWeight: 'semibold',
        lineHeight: 'normal',
      },
      caption: { fontFamily: 'sans', fontSize: 'xs', fontWeight: 'normal', lineHeight: 'normal' },
      overline: {
        fontFamily: 'sans',
        fontSize: 'xs',
        fontWeight: 'semibold',
        lineHeight: 'normal',
        letterSpacing: 'wide',
        textTransform: 'uppercase',
      },
    },
  },
} as const;

export type FontFamily = keyof typeof typography.fontFamily;
export type FontSize = keyof typeof typography.fontSize;
export type FontWeight = keyof typeof typography.fontWeight;
export type LineHeight = keyof typeof typography.lineHeight;

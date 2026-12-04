/**
 * InnovaSci Open Academy Design Tokens
 * Main export - all design tokens in one place
 * Source: Master Prompt v1.9 §18A, D86, D98
 */

export * from './colors';
export * from './typography';
export * from './spacing';

// Brand-specific tokens
export const brand = {
  // Seal and emblem
  seal: {
    // The Academy logo is the seal
    // Variants: colour, navy, white
    // Small mark for favicon/app icon
  },

  // Tagline (never shortened)
  tagline: 'Learn without limits. Lead without fear.',

  // Powered by line
  poweredBy: 'Powered by InnovaSci',

  // Parent emblem (INNOVASCI LIMITED)
  parentEmblem: {
    // Appears only in "Powered by InnovaSci" and as document watermark
  },

  // Stamp set (29 stamps total)
  stamps: {
    // 11 officer and office stamps
    officerStamps: [
      'Academic Director',
      'Registrar',
      'Admissions Office',
      'Examinations Office',
      'Finance Office',
      'Student Support',
      'Career Services',
      'Alumni and Communications',
      'Curriculum and Quality',
      'Data Protection Office',
      'Programme Lead',
    ],
    // 3 Programme Lead stamps by Domain
    programmeLeadStamps: [
      'Computational Life Sciences',
      'Computational Molecular Sciences',
      'Digital Agriculture',
    ],
    // 15 functional stamps
    functionalStamps: [
      'OFFICIAL',
      'CERTIFIED TRUE COPY',
      'ISSUED',
      'VERIFIED',
      'PAID',
      'RECEIVED',
      'APPROVED',
      'PROVISIONAL',
      'SUPERSEDED',
      'REVOKED',
      'VOID',
      'SPECIMEN',
      'CONFIDENTIAL',
      'EXEMPT',
      'DRAFT',
    ],
  },

  // Document look (web pages echo document look)
  documentLook: {
    background: 'white',
    headerRule: 'thin Aurora rule',
    panels: 'light blue information panels',
    steps: 'numbered steps',
    watermark: 'large seal watermark in three strengths',
    officerStamps: 'above signature lines',
    signatureField: 'dashed digital-signature field',
    verificationBox: 'with QR code',
    footer: 'tagline and Powered by InnovaSci',
    certificate: {
      outerBorder: 'navy',
      innerBorder: 'Aurora',
      qrCode: 'top left',
      officialStamp: 'included',
      font: 'Lora for names and titles',
    },
  },

  // Rounded corners
  roundedCorners: {
    sm: '12px',
    md: '20px',
    lg: '28px',
  },

  // Motion
  motion: {
    duration: '150-250ms',
    easing: 'ease-out',
    reducedMotion: 'off',
  },
} as const;

// CSS Custom Properties generator
export function generateCSSCustomProperties(): string {
  const { colours } = require('./colors');
  const { typography } = require('./typography');
  const { spacing, borderRadius, shadows, motion } = require('./spacing');

  let css = ':root {\n';

  // Colours
  css += `  --colour-purple: ${colours.purple};\n`;
  css += `  --colour-blue: ${colours.blue};\n`;
  css += `  --colour-deep-blue: ${colours.deepBlue};\n`;
  css += `  --colour-cyan: ${colours.cyan};\n`;
  css += `  --colour-electric-blue: ${colours.electricBlue};\n`;
  css += `  --colour-white: ${colours.white};\n`;
  css += `  --colour-dark-navy: ${colours.darkNavy};\n`;

  // Semantic colours
  css += `  --colour-primary: ${colours.primary.DEFAULT};\n`;
  css += `  --colour-background: ${colours.background.DEFAULT};\n`;
  css += `  --colour-text: ${colours.text.DEFAULT};\n`;
  css += `  --colour-text-on-primary: ${colours.text.onPrimary};\n`;
  css += `  --colour-link: ${colours.text.link};\n`;
  css += `  --colour-focus: ${colours.focus};\n`;
  css += `  --colour-ai: ${colours.ai};\n`;

  // Typography
  css += `  --font-sans: ${typography.fontFamily.sans.join(', ')};\n`;
  css += `  --font-display: ${typography.fontFamily.display.join(', ')};\n`;
  css += `  --font-serif: ${typography.fontFamily.serif.join(', ')};\n`;

  // Spacing
  Object.entries(spacing).forEach(([key, value]) => {
    css += `  --space-${key}: ${value};\n`;
  });

  // Border radius
  Object.entries(borderRadius).forEach(([key, value]) => {
    css += `  --radius-${key}: ${value};\n`;
  });

  // Shadows
  Object.entries(shadows).forEach(([key, value]) => {
    css += `  --shadow-${key}: ${value};\n`;
  });

  // Motion
  Object.entries(motion.duration).forEach(([key, value]) => {
    css += `  --duration-${key}: ${value};\n`;
  });

  css += '}\n';

  // Dark mode (if needed)
  css += '@media (prefers-color-scheme: dark) {\n';
  css += '  :root {\n';
  css += '    --colour-background: #102A72;\n';
  css += '    --colour-text: #FFFFFF;\n';
  css += '  }\n';
  css += '}\n';

  // Reduced motion
  css += '@media (prefers-reduced-motion: reduce) {\n';
  css += '  * {\n';
  css += '    animation-duration: 0.01ms !important;\n';
  css += '    transition-duration: 0.01ms !important;\n';
  css += '  }\n';
  css += '}\n';

  return css;
}
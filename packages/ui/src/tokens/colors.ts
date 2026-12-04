/**
 * InnovaSci Open Academy Design Tokens - Colours
 * Source: Master Prompt v1.9 §18A, D86, D98
 * These are the ONLY colours allowed in the product.
 * CI will fail on any colour outside these tokens and tints.
 */

export const colours = {
  // Primary palette - the seven colours
  purple: '#780AFA',
  blue: '#067FF2',
  deepBlue: '#035DF7',
  cyan: '#03C9CA',
  electricBlue: '#3A31F8',
  white: '#FFFFFF',
  darkNavy: '#102A72',

  // Semantic aliases
  primary: {
    DEFAULT: '#035DF7', // Deep Blue
    purple: '#780AFA',
    blue: '#067FF2',
    cyan: '#03C9CA',
    electricBlue: '#3A31F8',
    darkNavy: '#102A72',
  },

  // Background
  background: {
    DEFAULT: '#FFFFFF', // White
    dark: '#102A72',    // Dark Navy
  },

  // Text
  text: {
    DEFAULT: '#102A72', // Dark Navy on White
    onPrimary: '#FFFFFF', // White on Deep Blue/Purple/Electric Blue/Dark Navy
    onDarkNavy: '#FFFFFF',
    onCyan: '#102A72', // Cyan carries text only on Dark Navy
    link: '#035DF7',   // Links are Deep Blue
    muted: '#102A72',  // Dark Navy at 60% (rgba(16, 42, 114, 0.6))
  },

  // Status colours (never used alone - always with icon/label)
  status: {
    success: '#035DF7', // Deep Blue with check icon
    warning: '#780AFA', // Purple with alert icon
    error: '#035DF7',   // Deep Blue with error icon
    info: '#067FF2',    // InnovaSci Blue with info icon
  },

  // Focus ring
  focus: '#3A31F8', // Electric Blue

  // AI features
  ai: '#3A31F8', // Electric Blue

  // Gradients
  gradient: {
    aurora: 'linear-gradient(135deg, #03C9CA, #067FF2, #3A31F8, #780AFA)', // Cyan → InnovaSci Blue → Electric Blue → Purple
    deep: 'linear-gradient(135deg, #035DF7, #102A72)', // Deep Blue → Dark Navy
  },

  // Tints (10, 20, 40, 60, 80% of the seven colours)
  // These are generated as CSS custom properties
} as const;

export type ColourToken = keyof typeof colours;
export type PrimaryColour = keyof typeof colours.primary;
export type StatusColour = keyof typeof colours.status;

// Tint percentages allowed
export const tintPercentages = [10, 20, 40, 60, 80] as const;
export type TintPercentage = (typeof tintPercentages)[number];

// Grey scale (Dark Navy at 60, 40, 10%)
export const greys = {
  60: 'rgba(16, 42, 114, 0.6)',
  40: 'rgba(16, 42, 114, 0.4)',
  10: 'rgba(16, 42, 114, 0.1)',
} as const;

// Contrast ratios against white (WCAG 2.1 AA)
// Normal text needs 4.5:1, large text/UI components need 3:1
export const contrastRatios = {
  purple: 6.52,      // PASS
  blue: 3.94,        // PASS for large text only
  deepBlue: 5.37,    // PASS
  cyan: 2.06,        // FAIL on white, PASS on Dark Navy (6.40)
  electricBlue: 7.06, // PASS
  darkNavy: 13.16,   // PASS
} as const;

// Usage rules (enforced by CI)
// - Body text: Dark Navy on White
// - Links: Deep Blue
// - Primary buttons: Deep Blue, Purple, Electric Blue, or Dark Navy with white text
// - InnovaSci Blue: large text, icons, chart fills ONLY, never body text on white or white text
// - Cyan: carries text ONLY on Dark Navy
// - Electric Blue: AI features and focus rings
// - Colour never shows status alone: icon or label always goes with it
export const colourUsageRules = {
  bodyText: { colour: 'darkNavy', background: 'white' },
  links: { colour: 'deepBlue' },
  primaryButtons: { colours: ['deepBlue', 'purple', 'electricBlue', 'darkNavy'], text: 'white' },
  innovaSciBlue: { allowed: ['largeText', 'icons', 'chartFills'], forbidden: ['bodyTextOnWhite', 'whiteText'] },
  cyan: { allowed: ['textOnDarkNavy', 'decoration', 'chartFills', 'highlights'], forbidden: ['textOnWhite'] },
  electricBlue: { allowed: ['aiFeatures', 'focusRings'] },
  status: { rule: 'neverAlone', requires: ['icon', 'label'] },
} as const;
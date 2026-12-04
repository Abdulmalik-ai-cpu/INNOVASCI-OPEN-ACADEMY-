/**
 * InnovaSci Open Academy UI Package
 * Main entry point - exports all public API
 *
 * @package @innovasci/ui
 * @version 0.0.0
 */

// Design Tokens
export * from './tokens';

// Components
export * from './components';

// Hooks
export * from './hooks';

// Utilities
export * from './utils';

// Types
export type {
  // Colour types
  ColourToken,
  PrimaryColour,
  StatusColour,
  TintPercentage,

  // Typography types
  FontFamily,
  FontSize,
  FontWeight,
  LineHeight,

  // Spacing types
  Spacing,
  BorderRadius,
  Shadow,
  MotionDuration,
  MotionEasing,
  ZIndex,
  Breakpoint,
  ContainerSize,
} from './tokens';

// Re-export React types for convenience
export type {
  ReactNode,
  ReactElement,
  ComponentPropsWithoutRef,
  ForwardRefExoticComponent,
  RefAttributes,
} from 'react';

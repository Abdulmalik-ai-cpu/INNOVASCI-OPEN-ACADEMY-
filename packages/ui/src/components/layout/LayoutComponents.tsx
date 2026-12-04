/**
 * InnovaSci Open Academy Layout Components
 * Button, Card, Container, Section, Grid, Stack
 */

import React from 'react';
import { cn } from '../../utils';
import { colours, borderRadius, shadows, spacing, motion } from '../../tokens';

// ============================================================
// BUTTON
// ============================================================

export interface ButtonProps extends React.ButtonHTMLAttributes<HTMLButtonElement> {
  variant?: 'primary' | 'secondary' | 'outline' | 'ghost' | 'destructive' | 'ai';
  size?: 'sm' | 'md' | 'lg';
  fullWidth?: boolean;
  loading?: boolean;
  icon?: React.ReactNode;
  iconPosition?: 'left' | 'right';
}

export const Button = React.forwardRef<HTMLButtonElement, ButtonProps>(
  (
    {
      children,
      variant = 'primary',
      size = 'md',
      fullWidth = false,
      loading = false,
      icon,
      iconPosition = 'left',
      className,
      disabled,
      style,
      ...props
    },
    ref
  ) => {
    const variantStyles: Record<string, React.CSSProperties> = {
      primary: {
        backgroundColor: colours.deepBlue,
        color: colours.white,
        border: 'none',
      },
      secondary: {
        backgroundColor: colours.purple,
        color: colours.white,
        border: 'none',
      },
      outline: {
        backgroundColor: 'transparent',
        color: colours.deepBlue,
        border: `2px solid ${colours.deepBlue}`,
      },
      ghost: {
        backgroundColor: 'transparent',
        color: colours.deepBlue,
        border: 'none',
      },
      destructive: {
        backgroundColor: colours.deepBlue, // Deep Blue with error icon per rules
        color: colours.white,
        border: 'none',
      },
      ai: {
        backgroundColor: colours.electricBlue,
        color: colours.white,
        border: 'none',
      },
    };

    const sizeStyles: Record<string, React.CSSProperties> = {
      sm: { padding: `${spacing[2]} ${spacing[4]}`, fontSize: '0.875rem', height: '36px' },
      md: { padding: `${spacing[3]} ${spacing[6]}`, fontSize: '1rem', height: '44px' },
      lg: { padding: `${spacing[4]} ${spacing[8]}`, fontSize: '1.125rem', height: '52px' },
    };

    const baseStyle: React.CSSProperties = {
      display: 'inline-flex',
      alignItems: 'center',
      justifyContent: 'center',
      gap: spacing[2],
      fontFamily: 'Inter, system-ui, sans-serif',
      fontWeight: 600,
      borderRadius: borderRadius.lg,
      cursor: disabled || loading ? 'not-allowed' : 'pointer',
      opacity: disabled || loading ? 0.6 : 1,
      transition: `all ${motion.duration.fast} ${motion.easing.easeOut}`,
      boxShadow: shadows.sm,
      width: fullWidth ? '100%' : 'auto',
      ...sizeStyles[size],
      ...variantStyles[variant],
      ...style,
    };

    return (
      <button
        ref={ref}
        className={cn('btn', className)}
        style={baseStyle}
        disabled={disabled || loading}
        {...props}
      >
        {loading ? (
          <svg
            className="animate-spin"
            width="20"
            height="20"
            viewBox="0 0 24 24"
            fill="none"
            xmlns="http://www.w3.org/2000/svg"
          >
            <circle
              cx="12"
              cy="12"
              r="10"
              stroke="currentColor"
              strokeWidth="3"
              strokeLinecap="round"
              strokeDasharray="31.4 31.4"
            />
          </svg>
        ) : iconPosition === 'left' && icon ? (
          <span>{icon}</span>
        ) : null}
        <span>{children}</span>
        {iconPosition === 'right' && icon && !loading && <span>{icon}</span>}
      </button>
    );
  }
);

Button.displayName = 'Button';

// ============================================================
// CARD
// ============================================================

export interface CardProps extends React.HTMLAttributes<HTMLDivElement> {
  variant?: 'default' | 'outlined' | 'elevated' | 'interactive';
  padding?: 'none' | 'sm' | 'md' | 'lg';
}

export const Card = React.forwardRef<HTMLDivElement, CardProps>(
  ({ children, variant = 'default', padding = 'md', className, style, ...props }, ref) => {
    const variantStyles: Record<string, React.CSSProperties> = {
      default: { backgroundColor: colours.white, boxShadow: shadows.sm },
      outlined: {
        backgroundColor: colours.white,
        border: `1px solid rgba(16, 42, 114, 0.1)`,
        boxShadow: 'none',
      },
      elevated: { backgroundColor: colours.white, boxShadow: shadows.lg },
      interactive: {
        backgroundColor: colours.white,
        boxShadow: shadows.sm,
        cursor: 'pointer',
        transition: `box-shadow ${motion.duration.normal} ${motion.easing.easeOut}`,
      },
    };

    const paddingStyles: Record<string, React.CSSProperties> = {
      none: { padding: 0 },
      sm: { padding: spacing[4] },
      md: { padding: spacing[6] },
      lg: { padding: spacing[8] },
    };

    return (
      <div
        ref={ref}
        className={cn('card', className)}
        style={{
          borderRadius: borderRadius.xl,
          ...variantStyles[variant],
          ...paddingStyles[padding],
          ...style,
        }}
        {...props}
      >
        {children}
      </div>
    );
  }
);

Card.displayName = 'Card';

// Card sub-components
export const CardHeader: React.FC<React.HTMLAttributes<HTMLDivElement>> = ({
  children,
  className,
  ...props
}) => (
  <div className={cn('card-header', className)} style={{ marginBottom: spacing[4] }} {...props}>
    {children}
  </div>
);

export const CardTitle: React.FC<React.HTMLAttributes<HTMLHeadingElement>> = ({
  children,
  className,
  ...props
}) => (
  <h3
    className={cn('card-title', className)}
    style={{
      fontFamily: 'Inter Display, Inter, system-ui, sans-serif',
      fontSize: '1.25rem',
      fontWeight: 600,
      color: colours.darkNavy,
      margin: 0,
    }}
    {...props}
  >
    {children}
  </h3>
);

export const CardDescription: React.FC<React.HTMLAttributes<HTMLParagraphElement>> = ({
  children,
  className,
  ...props
}) => (
  <p
    className={cn('card-description', className)}
    style={{ fontSize: '0.875rem', color: 'rgba(16, 42, 114, 0.7)', margin: `${spacing[1]} 0 0 0` }}
    {...props}
  >
    {children}
  </p>
);

export const CardContent: React.FC<React.HTMLAttributes<HTMLDivElement>> = ({
  children,
  className,
  ...props
}) => (
  <div className={cn('card-content', className)} {...props}>
    {children}
  </div>
);

export const CardFooter: React.FC<React.HTMLAttributes<HTMLDivElement>> = ({
  children,
  className,
  ...props
}) => (
  <div
    className={cn('card-footer', className)}
    style={{
      marginTop: spacing[4],
      paddingTop: spacing[4],
      borderTop: `1px solid rgba(16, 42, 114, 0.1)`,
    }}
    {...props}
  >
    {children}
  </div>
);

// ============================================================
// CONTAINER
// ============================================================

export interface ContainerProps extends React.HTMLAttributes<HTMLDivElement> {
  size?: 'sm' | 'md' | 'lg' | 'xl' | '2xl' | 'full';
}

export const Container = React.forwardRef<HTMLDivElement, ContainerProps>(
  ({ children, size = 'xl', className, style, ...props }, ref) => {
    const maxWidths: Record<string, string> = {
      sm: '640px',
      md: '768px',
      lg: '1024px',
      xl: '1280px',
      '2xl': '1400px',
      full: '100%',
    };

    return (
      <div
        ref={ref}
        className={cn('container', className)}
        style={{
          width: '100%',
          maxWidth: maxWidths[size],
          marginLeft: 'auto',
          marginRight: 'auto',
          paddingLeft: spacing[4],
          paddingRight: spacing[4],
          ...style,
        }}
        {...props}
      >
        {children}
      </div>
    );
  }
);

Container.displayName = 'Container';

// ============================================================
// SECTION
// ============================================================

export interface SectionProps extends React.HTMLAttributes<HTMLElement> {
  variant?: 'default' | 'alt' | 'dark';
  size?: 'sm' | 'md' | 'lg';
}

export const Section = React.forwardRef<HTMLElement, SectionProps>(
  ({ children, variant = 'default', size = 'md', className, style, ...props }, ref) => {
    const variantStyles: Record<string, React.CSSProperties> = {
      default: { backgroundColor: colours.white },
      alt: { backgroundColor: 'rgba(16, 42, 114, 0.03)' },
      dark: { backgroundColor: colours.darkNavy, color: colours.white },
    };

    const sizeStyles: Record<string, React.CSSProperties> = {
      sm: { paddingTop: spacing[10], paddingBottom: spacing[10] },
      md: { paddingTop: spacing[16], paddingBottom: spacing[16] },
      lg: { paddingTop: spacing[24], paddingBottom: spacing[24] },
    };

    return (
      <section
        ref={ref}
        className={cn('section', className)}
        style={{
          ...variantStyles[variant],
          ...sizeStyles[size],
          ...style,
        }}
        {...props}
      >
        <Container>{children}</Container>
      </section>
    );
  }
);

Section.displayName = 'Section';

// ============================================================
// GRID
// ============================================================

export interface GridProps extends React.HTMLAttributes<HTMLDivElement> {
  columns?: 1 | 2 | 3 | 4 | 5 | 6 | 12;
  gap?: keyof typeof spacing;
  responsive?: boolean;
}

export const Grid = React.forwardRef<HTMLDivElement, GridProps>(
  ({ children, columns = 12, gap = 6, responsive = true, className, style, ...props }, ref) => {
    return (
      <div
        ref={ref}
        className={cn('grid', className)}
        style={{
          display: 'grid',
          gridTemplateColumns: responsive ? `repeat(${columns}, 1fr)` : `repeat(${columns}, 1fr)`,
          gap: spacing[gap],
          ...style,
        }}
        {...props}
      >
        {children}
      </div>
    );
  }
);

Grid.displayName = 'Grid';

// ============================================================
// STACK (Flexbox wrapper)
// ============================================================

export interface StackProps extends React.HTMLAttributes<HTMLDivElement> {
  direction?: 'vertical' | 'horizontal';
  gap?: keyof typeof spacing;
  align?: 'start' | 'center' | 'end' | 'stretch';
  justify?: 'start' | 'center' | 'end' | 'between' | 'around';
  wrap?: boolean;
}

export const Stack = React.forwardRef<HTMLDivElement, StackProps>(
  (
    {
      children,
      direction = 'vertical',
      gap = 4,
      align = 'stretch',
      justify = 'start',
      wrap = false,
      className,
      style,
      ...props
    },
    ref
  ) => {
    const flexDirection = direction === 'vertical' ? 'column' : 'row';
    return (
      <div
        ref={ref}
        className={cn('stack', className)}
        style={{
          display: 'flex',
          flexDirection,
          gap: spacing[gap],
          alignItems: align,
          justifyContent: justify,
          flexWrap: wrap ? 'wrap' : 'nowrap',
          ...style,
        }}
        {...props}
      >
        {children}
      </div>
    );
  }
);

Stack.displayName = 'Stack';

// ============================================================
// DIVIDER
// ============================================================

export interface DividerProps extends React.HTMLAttributes<HTMLHRElement> {
  variant?: 'default' | 'aurora' | 'dashed';
  orientation?: 'horizontal' | 'vertical';
  label?: string;
}

export const Divider = React.forwardRef<HTMLHRElement, DividerProps>(
  ({ variant = 'default', orientation = 'horizontal', label, className, style, ...props }, ref) => {
    const variantStyles: Record<string, React.CSSProperties> = {
      default: { borderColor: 'rgba(16, 42, 114, 0.1)', borderWidth: '1px' },
      aurora: {
        borderImage: 'linear-gradient(135deg, #03C9CA, #067FF2, #3A31F8, #780AFA) 1',
        borderWidth: '1px',
      },
      dashed: { borderColor: 'rgba(16, 42, 114, 0.2)', borderWidth: '1px', borderStyle: 'dashed' },
    };

    if (orientation === 'vertical') {
      return (
        <hr
          ref={ref}
          className={cn('divider divider-vertical', className)}
          style={{
            width: '1px',
            height: '100%',
            border: 'none',
            borderLeft: variantStyles[variant].borderColor
              ? `1px solid ${variantStyles[variant].borderColor}`
              : 'none',
            borderImage: variantStyles[variant].borderImage,
            ...style,
          }}
          {...props}
        />
      );
    }

    if (label) {
      return (
        <div
          className={cn('divider-with-label', className)}
          style={{ display: 'flex', alignItems: 'center', gap: spacing[4], ...style }}
        >
          <hr
            ref={ref}
            className="divider"
            style={{
              flex: 1,
              border: 'none',
              borderTop: variantStyles[variant].borderColor
                ? `1px solid ${variantStyles[variant].borderColor}`
                : 'none',
              borderImage: variantStyles[variant].borderImage,
            }}
          />
          <span
            style={{
              fontSize: '0.75rem',
              color: 'rgba(16, 42, 114, 0.6)',
              textTransform: 'uppercase',
              letterSpacing: '0.05em',
            }}
          >
            {label}
          </span>
          <hr
            className="divider"
            style={{
              flex: 1,
              border: 'none',
              borderTop: variantStyles[variant].borderColor
                ? `1px solid ${variantStyles[variant].borderColor}`
                : 'none',
              borderImage: variantStyles[variant].borderImage,
            }}
          />
        </div>
      );
    }

    return (
      <hr
        ref={ref}
        className={cn('divider', className)}
        style={{
          border: 'none',
          borderTop: variantStyles[variant].borderColor
            ? `1px solid ${variantStyles[variant].borderColor}`
            : 'none',
          borderImage: variantStyles[variant].borderImage,
          ...style,
        }}
        {...props}
      />
    );
  }
);

Divider.displayName = 'Divider';

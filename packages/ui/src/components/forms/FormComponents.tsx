/**
 * InnovaSci Open Academy Form Components
 * Input, Select, Textarea, Checkbox, Radio, Label, Field, Form
 */

import React, { forwardRef, useId } from 'react';
import { cn } from '../../utils';
import { colours, borderRadius, spacing, motion, shadows, typography } from '../../tokens';

// ============================================================
// LABEL
// ============================================================

export interface LabelProps extends React.LabelHTMLAttributes<HTMLLabelElement> {
  required?: boolean;
  size?: 'sm' | 'md' | 'lg';
}

export const Label = forwardRef<HTMLLabelElement, LabelProps>(
  ({ children, required = false, size = 'md', className, style, ...props }, ref) => {
    const sizeStyles: Record<string, React.CSSProperties> = {
      sm: { fontSize: typography.fontSize.sm },
      md: { fontSize: typography.fontSize.base },
      lg: { fontSize: typography.fontSize.lg },
    };

    return (
      <label
        ref={ref}
        className={cn('form-label', className)}
        style={{
          display: 'block',
          fontFamily: typography.fontFamily.sans.join(', '),
          fontWeight: typography.fontWeight.medium,
          color: colours.darkNavy,
          marginBottom: spacing[2],
          ...sizeStyles[size],
          ...style,
        }}
        {...props}
      >
        {children}
        {required && (
          <span style={{ color: colours.deepBlue, marginLeft: spacing[1] }} aria-hidden="true">
            *
          </span>
        )}
      </label>
    );
  }
);

Label.displayName = 'Label';

// ============================================================
// INPUT
// ============================================================

export interface InputProps extends Omit<React.InputHTMLAttributes<HTMLInputElement>, 'size'> {
  label?: string;
  error?: string;
  hint?: string;
  size?: 'sm' | 'md' | 'lg';
  leftIcon?: React.ReactNode;
  rightIcon?: React.ReactNode;
}

export const Input = forwardRef<HTMLInputElement, InputProps>(
  (
    {
      label,
      error,
      hint,
      size = 'md',
      leftIcon,
      rightIcon,
      className,
      style,
      id: providedId,
      ...props
    },
    ref
  ) => {
    const generatedId = useId();
    const id = providedId || generatedId;
    const errorId = `${id}-error`;
    const hintId = `${id}-hint`;

    const sizeStyles: Record<string, React.CSSProperties> = {
      sm: {
        padding: `${spacing[2]} ${spacing[3]}`,
        fontSize: typography.fontSize.sm,
        height: '36px',
      },
      md: {
        padding: `${spacing[3]} ${spacing[4]}`,
        fontSize: typography.fontSize.base,
        height: '44px',
      },
      lg: {
        padding: `${spacing[4]} ${spacing[5]}`,
        fontSize: typography.fontSize.lg,
        height: '52px',
      },
    };

    const baseStyle: React.CSSProperties = {
      width: '100%',
      fontFamily: typography.fontFamily.sans.join(', '),
      borderRadius: borderRadius.lg,
      border: `1px solid ${error ? colours.deepBlue : 'rgba(16, 42, 114, 0.2)'}`,
      backgroundColor: colours.white,
      color: colours.darkNavy,
      transition: `border-color ${motion.duration.fast} ${motion.easing.easeOut}, box-shadow ${motion.duration.fast} ${motion.easing.easeOut}`,
      outline: 'none',
      boxSizing: 'border-box',
      ...sizeStyles[size],
      ...style,
    };

    const focusStyle: React.CSSProperties = {
      borderColor: colours.deepBlue,
      boxShadow: `0 0 0 3px rgba(3, 93, 247, 0.2)`,
    };

    return (
      <div className={cn('form-field', className)}>
        {label && (
          <Label htmlFor={id} size={size}>
            {label}
          </Label>
        )}
        <div style={{ position: 'relative', display: 'flex', alignItems: 'center' }}>
          {leftIcon && (
            <span
              style={{
                position: 'absolute',
                left: spacing[3],
                color: 'rgba(16, 42, 114, 0.5)',
                pointerEvents: 'none',
              }}
            >
              {leftIcon}
            </span>
          )}
          <input
            ref={ref}
            id={id}
            className={cn('form-input')}
            style={{
              ...baseStyle,
              paddingLeft: leftIcon ? spacing[10] : baseStyle.paddingLeft,
              paddingRight: rightIcon ? spacing[10] : baseStyle.paddingRight,
            }}
            aria-invalid={error ? 'true' : 'false'}
            aria-describedby={error ? errorId : hint ? hintId : undefined}
            {...props}
          />
          {rightIcon && (
            <span
              style={{
                position: 'absolute',
                right: spacing[3],
                color: 'rgba(16, 42, 114, 0.5)',
                pointerEvents: 'none',
              }}
            >
              {rightIcon}
            </span>
          )}
        </div>
        {error && (
          <p
            id={errorId}
            className="form-error"
            style={{
              fontSize: typography.fontSize.sm,
              color: colours.deepBlue,
              marginTop: spacing[1],
              display: 'flex',
              alignItems: 'center',
              gap: spacing[1],
            }}
          >
            <svg
              width="14"
              height="14"
              viewBox="0 0 24 24"
              fill="none"
              stroke="currentColor"
              strokeWidth="2"
              aria-hidden="true"
            >
              <circle cx="12" cy="12" r="10" />
              <line x1="12" y1="8" x2="12" y2="12" />
              <line x1="12" y1="16" x2="12.01" y2="16" />
            </svg>
            {error}
          </p>
        )}
        {hint && !error && (
          <p
            id={hintId}
            className="form-hint"
            style={{
              fontSize: typography.fontSize.sm,
              color: 'rgba(16, 42, 114, 0.75)',
              marginTop: spacing[1],
            }}
          >
            {hint}
          </p>
        )}
      </div>
    );
  }
);

Input.displayName = 'Input';

// ============================================================
// TEXTAREA
// ============================================================

export interface TextareaProps extends React.TextareaHTMLAttributes<HTMLTextAreaElement> {
  label?: string;
  error?: string;
  hint?: string;
  size?: 'sm' | 'md' | 'lg';
  rows?: number;
}

export const Textarea = forwardRef<HTMLTextAreaElement, TextareaProps>(
  (
    { label, error, hint, size = 'md', rows = 4, className, style, id: providedId, ...props },
    ref
  ) => {
    const generatedId = useId();
    const id = providedId || generatedId;
    const errorId = `${id}-error`;
    const hintId = `${id}-hint`;

    const sizeStyles: Record<string, React.CSSProperties> = {
      sm: { padding: `${spacing[2]} ${spacing[3]}`, fontSize: typography.fontSize.sm },
      md: { padding: `${spacing[3]} ${spacing[4]}`, fontSize: typography.fontSize.base },
      lg: { padding: `${spacing[4]} ${spacing[5]}`, fontSize: typography.fontSize.lg },
    };

    const baseStyle: React.CSSProperties = {
      width: '100%',
      minHeight: rows * 28,
      fontFamily: typography.fontFamily.sans.join(', '),
      borderRadius: borderRadius.lg,
      border: `1px solid ${error ? colours.deepBlue : 'rgba(16, 42, 114, 0.2)'}`,
      backgroundColor: colours.white,
      color: colours.darkNavy,
      resize: 'vertical',
      transition: `border-color ${motion.duration.fast} ${motion.easing.easeOut}, box-shadow ${motion.duration.fast} ${motion.easing.easeOut}`,
      outline: 'none',
      boxSizing: 'border-box',
      ...sizeStyles[size],
      ...style,
    };

    return (
      <div className={cn('form-field', className)}>
        {label && (
          <Label htmlFor={id} size={size}>
            {label}
          </Label>
        )}
        <textarea
          ref={ref}
          id={id}
          className={cn('form-textarea')}
          style={baseStyle}
          rows={rows}
          aria-invalid={error ? 'true' : 'false'}
          aria-describedby={error ? errorId : hint ? hintId : undefined}
          {...props}
        />
        {error && (
          <p
            id={errorId}
            className="form-error"
            style={{
              fontSize: typography.fontSize.sm,
              color: colours.deepBlue,
              marginTop: spacing[1],
              display: 'flex',
              alignItems: 'center',
              gap: spacing[1],
            }}
          >
            <svg
              width="14"
              height="14"
              viewBox="0 0 24 24"
              fill="none"
              stroke="currentColor"
              strokeWidth="2"
              aria-hidden="true"
            >
              <circle cx="12" cy="12" r="10" />
              <line x1="12" y1="8" x2="12" y2="12" />
              <line x1="12" y1="16" x2="12.01" y2="16" />
            </svg>
            {error}
          </p>
        )}
        {hint && !error && (
          <p
            id={hintId}
            className="form-hint"
            style={{
              fontSize: typography.fontSize.sm,
              color: 'rgba(16, 42, 114, 0.75)',
              marginTop: spacing[1],
            }}
          >
            {hint}
          </p>
        )}
      </div>
    );
  }
);

Textarea.displayName = 'Textarea';

// ============================================================
// SELECT
// ============================================================

export interface SelectOption {
  value: string;
  label: string;
  disabled?: boolean;
}

export interface SelectProps extends Omit<React.SelectHTMLAttributes<HTMLSelectElement>, 'size'> {
  label?: string;
  error?: string;
  hint?: string;
  size?: 'sm' | 'md' | 'lg';
  options: SelectOption[];
  placeholder?: string;
}

export const Select = forwardRef<HTMLSelectElement, SelectProps>(
  (
    {
      label,
      error,
      hint,
      size = 'md',
      options,
      placeholder,
      className,
      style,
      id: providedId,
      ...props
    },
    ref
  ) => {
    const generatedId = useId();
    const id = providedId || generatedId;
    const errorId = `${id}-error`;
    const hintId = `${id}-hint`;

    const sizeStyles: Record<string, React.CSSProperties> = {
      sm: {
        padding: `${spacing[2]} ${spacing[3]}`,
        fontSize: typography.fontSize.sm,
        height: '36px',
      },
      md: {
        padding: `${spacing[3]} ${spacing[4]}`,
        fontSize: typography.fontSize.base,
        height: '44px',
      },
      lg: {
        padding: `${spacing[4]} ${spacing[5]}`,
        fontSize: typography.fontSize.lg,
        height: '52px',
      },
    };

    const baseStyle: React.CSSProperties = {
      width: '100%',
      fontFamily: typography.fontFamily.sans.join(', '),
      borderRadius: borderRadius.lg,
      border: `1px solid ${error ? colours.deepBlue : 'rgba(16, 42, 114, 0.2)'}`,
      backgroundColor: colours.white,
      color: colours.darkNavy,
      appearance: 'none',
      backgroundImage: `url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='20' height='20' viewBox='0 0 24 24' fill='none' stroke='%23102A72' stroke-width='2'%3E%3Cpath d='M6 9l6 6 6-6'/%3E%3C/svg%3E")`,
      backgroundRepeat: 'no-repeat',
      backgroundPosition: 'right 12px center',
      paddingRight: spacing[10],
      transition: `border-color ${motion.duration.fast} ${motion.easing.easeOut}, box-shadow ${motion.duration.fast} ${motion.easing.easeOut}`,
      outline: 'none',
      ...sizeStyles[size],
      ...style,
    };

    return (
      <div className={cn('form-field', className)}>
        {label && (
          <Label htmlFor={id} size={size}>
            {label}
          </Label>
        )}
        <select
          ref={ref}
          id={id}
          className={cn('form-select')}
          style={baseStyle}
          aria-invalid={error ? 'true' : 'false'}
          aria-describedby={error ? errorId : hint ? hintId : undefined}
          {...props}
        >
          {placeholder && (
            <option value="" disabled>
              {placeholder}
            </option>
          )}
          {options.map(option => (
            <option key={option.value} value={option.value} disabled={option.disabled}>
              {option.label}
            </option>
          ))}
        </select>
        {error && (
          <p
            id={errorId}
            className="form-error"
            style={{
              fontSize: typography.fontSize.sm,
              color: colours.deepBlue,
              marginTop: spacing[1],
              display: 'flex',
              alignItems: 'center',
              gap: spacing[1],
            }}
          >
            <svg
              width="14"
              height="14"
              viewBox="0 0 24 24"
              fill="none"
              stroke="currentColor"
              strokeWidth="2"
              aria-hidden="true"
            >
              <circle cx="12" cy="12" r="10" />
              <line x1="12" y1="8" x2="12" y2="12" />
              <line x1="12" y1="16" x2="12.01" y2="16" />
            </svg>
            {error}
          </p>
        )}
        {hint && !error && (
          <p
            id={hintId}
            className="form-hint"
            style={{
              fontSize: typography.fontSize.sm,
              color: 'rgba(16, 42, 114, 0.75)',
              marginTop: spacing[1],
            }}
          >
            {hint}
          </p>
        )}
      </div>
    );
  }
);

Select.displayName = 'Select';

// ============================================================
// CHECKBOX
// ============================================================

export interface CheckboxProps extends Omit<
  React.InputHTMLAttributes<HTMLInputElement>,
  'type' | 'size'
> {
  label?: string;
  description?: string;
  size?: 'sm' | 'md' | 'lg';
  indeterminate?: boolean;
}

export const Checkbox = forwardRef<HTMLInputElement, CheckboxProps>(
  (
    {
      label,
      description,
      size = 'md',
      indeterminate = false,
      className,
      style,
      id: providedId,
      ...props
    },
    ref
  ) => {
    const generatedId = useId();
    const id = providedId || generatedId;

    const sizeMap = { sm: 16, md: 20, lg: 24 };
    const boxSize = sizeMap[size];

    const checkIcon = (
      <svg
        width={boxSize * 0.6}
        height={boxSize * 0.6}
        viewBox="0 0 24 24"
        fill="none"
        stroke="white"
        strokeWidth="3"
        strokeLinecap="round"
        strokeLinejoin="round"
      >
        <polyline points="20 6 9 17 4 12" />
      </svg>
    );

    const indeterminateIcon = (
      <svg
        width={boxSize * 0.6}
        height={boxSize * 0.6}
        viewBox="0 0 24 24"
        fill="none"
        stroke="white"
        strokeWidth="3"
        strokeLinecap="round"
      >
        <line x1="5" y1="12" x2="19" y2="12" />
      </svg>
    );

    return (
      <div
        className={cn('form-field form-checkbox', className)}
        style={{ display: 'flex', alignItems: 'flex-start', gap: spacing[3], ...style }}
      >
        <div style={{ position: 'relative', flexShrink: 0 }}>
          <input
            ref={ref}
            type="checkbox"
            id={id}
            className="sr-only"
            aria-describedby={description ? `${id}-desc` : undefined}
            {...props}
          />
          <div
            style={{
              width: boxSize,
              height: boxSize,
              borderRadius: borderRadius.sm,
              border: `2px solid ${props.checked || indeterminate ? colours.deepBlue : 'rgba(16, 42, 114, 0.3)'}`,
              backgroundColor: props.checked || indeterminate ? colours.deepBlue : 'transparent',
              display: 'flex',
              alignItems: 'center',
              justifyContent: 'center',
              transition: `all ${motion.duration.fast} ${motion.easing.easeOut}`,
              cursor: props.disabled ? 'not-allowed' : 'pointer',
              opacity: props.disabled ? 0.5 : 1,
            }}
            aria-hidden="true"
          >
            {indeterminate ? indeterminateIcon : props.checked ? checkIcon : null}
          </div>
        </div>
        <div style={{ flex: 1, paddingTop: spacing[1] }}>
          {label && (
            <Label
              htmlFor={id}
              style={{ cursor: props.disabled ? 'not-allowed' : 'pointer', marginBottom: 0 }}
            >
              {label}
            </Label>
          )}
          {description && (
            <p
              id={`${id}-desc`}
              style={{
                fontSize: typography.fontSize.sm,
                color: 'rgba(16, 42, 114, 0.75)',
                marginTop: spacing[1],
              }}
            >
              {description}
            </p>
          )}
        </div>
      </div>
    );
  }
);

Checkbox.displayName = 'Checkbox';

// ============================================================
// RADIO GROUP
// ============================================================

export interface RadioOption {
  value: string;
  label: string;
  description?: string;
  disabled?: boolean;
}

export interface RadioGroupProps extends Omit<
  React.FieldsetHTMLAttributes<HTMLFieldSetElement>,
  'onChange'
> {
  label?: string;
  error?: string;
  options: RadioOption[];
  value?: string;
  onChange?: (value: string) => void;
  size?: 'sm' | 'md' | 'lg';
  orientation?: 'vertical' | 'horizontal';
}

export const RadioGroup = forwardRef<HTMLFieldSetElement, RadioGroupProps>(
  (
    {
      label,
      error,
      options,
      value,
      onChange,
      size = 'md',
      orientation = 'vertical',
      className,
      style,
      id: providedId,
      ...props
    },
    ref
  ) => {
    const generatedId = useId();
    const groupId = providedId || generatedId;
    const errorId = `${groupId}-error`;

    const sizeMap = { sm: 16, md: 20, lg: 24 };
    const boxSize = sizeMap[size];
    const flexDirection = orientation === 'vertical' ? 'column' : 'row';

    const dotIcon = (
      <svg width={boxSize * 0.5} height={boxSize * 0.5} viewBox="0 0 24 24" fill="white">
        <circle cx="12" cy="12" r={boxSize * 0.2} />
      </svg>
    );

    return (
      <fieldset
        ref={ref}
        className={cn('form-radiogroup', className)}
        style={{ border: 'none', padding: 0, margin: 0, ...style }}
        {...props}
      >
        {label && (
          <legend
            style={{
              fontFamily: typography.fontFamily.sans.join(', '),
              fontWeight: typography.fontWeight.medium,
              fontSize: typography.fontSize.base,
              color: colours.darkNavy,
              marginBottom: spacing[3],
            }}
          >
            {label}
          </legend>
        )}
        <div
          style={{
            display: 'flex',
            flexDirection,
            gap: orientation === 'vertical' ? spacing[3] : spacing[6],
          }}
        >
          {options.map(option => (
            <label
              key={option.value}
              style={{
                display: 'flex',
                alignItems: 'flex-start',
                gap: spacing[3],
                cursor: option.disabled ? 'not-allowed' : 'pointer',
                opacity: option.disabled ? 0.5 : 1,
              }}
            >
              <div style={{ position: 'relative', flexShrink: 0 }}>
                <input
                  type="radio"
                  name={groupId}
                  value={option.value}
                  checked={value === option.value}
                  onChange={() => onChange?.(option.value)}
                  disabled={option.disabled}
                  className="sr-only"
                  aria-describedby={
                    option.description ? `${groupId}-${option.value}-desc` : undefined
                  }
                />
                <div
                  style={{
                    width: boxSize,
                    height: boxSize,
                    borderRadius: '50%',
                    border: `2px solid ${value === option.value ? colours.deepBlue : 'rgba(16, 42, 114, 0.3)'}`,
                    backgroundColor: 'transparent',
                    display: 'flex',
                    alignItems: 'center',
                    justifyContent: 'center',
                    transition: `all ${motion.duration.fast} ${motion.easing.easeOut}`,
                  }}
                  aria-hidden="true"
                >
                  {value === option.value ? (
                    <div
                      style={{
                        width: boxSize * 0.5,
                        height: boxSize * 0.5,
                        borderRadius: '50%',
                        backgroundColor: colours.deepBlue,
                      }}
                    />
                  ) : null}
                </div>
              </div>
              <div>
                <span
                  style={{
                    fontFamily: typography.fontFamily.sans.join(', '),
                    fontSize: typography.fontSize.base,
                    color: colours.darkNavy,
                  }}
                >
                  {option.label}
                </span>
                {option.description && (
                  <p
                    id={`${groupId}-${option.value}-desc`}
                    style={{
                      fontSize: typography.fontSize.sm,
                      color: 'rgba(16, 42, 114, 0.75)',
                      marginTop: spacing[1],
                    }}
                  >
                    {option.description}
                  </p>
                )}
              </div>
            </label>
          ))}
        </div>
        {error && (
          <p
            id={errorId}
            className="form-error"
            style={{
              fontSize: typography.fontSize.sm,
              color: colours.deepBlue,
              marginTop: spacing[2],
              display: 'flex',
              alignItems: 'center',
              gap: spacing[1],
            }}
          >
            <svg
              width="14"
              height="14"
              viewBox="0 0 24 24"
              fill="none"
              stroke="currentColor"
              strokeWidth="2"
              aria-hidden="true"
            >
              <circle cx="12" cy="12" r="10" />
              <line x1="12" y1="8" x2="12" y2="12" />
              <line x1="12" y1="16" x2="12.01" y2="16" />
            </svg>
            {error}
          </p>
        )}
      </fieldset>
    );
  }
);

RadioGroup.displayName = 'RadioGroup';

// ============================================================
// SWITCH
// ============================================================

export interface SwitchProps extends Omit<
  React.InputHTMLAttributes<HTMLInputElement>,
  'type' | 'size'
> {
  label?: string;
  description?: string;
  size?: 'sm' | 'md' | 'lg';
}

export const Switch = forwardRef<HTMLInputElement, SwitchProps>(
  ({ label, description, size = 'md', className, style, id: providedId, ...props }, ref) => {
    const generatedId = useId();
    const id = providedId || generatedId;

    const sizeMap = {
      sm: { width: 36, height: 20, thumb: 16 },
      md: { width: 44, height: 24, thumb: 20 },
      lg: { width: 52, height: 28, thumb: 24 },
    };
    const { width, height, thumb } = sizeMap[size];

    return (
      <div
        className={cn('form-field form-switch', className)}
        style={{ display: 'flex', alignItems: 'center', gap: spacing[3], ...style }}
      >
        <div style={{ position: 'relative', flexShrink: 0 }}>
          <input
            ref={ref}
            type="checkbox"
            id={id}
            className="sr-only"
            aria-describedby={description ? `${id}-desc` : undefined}
            {...props}
          />
          <div
            style={{
              width,
              height,
              borderRadius: height,
              backgroundColor: props.checked ? colours.deepBlue : 'rgba(16, 42, 114, 0.2)',
              border: 'none',
              position: 'relative',
              transition: `background-color ${motion.duration.fast} ${motion.easing.easeOut}`,
              cursor: props.disabled ? 'not-allowed' : 'pointer',
              opacity: props.disabled ? 0.5 : 1,
            }}
            aria-hidden="true"
          >
            <div
              style={{
                width: thumb,
                height: thumb,
                borderRadius: '50%',
                backgroundColor: colours.white,
                boxShadow: shadows.md,
                position: 'absolute',
                top: (height - thumb) / 2,
                left: props.checked ? width - thumb - (height - thumb) / 2 : (height - thumb) / 2,
                transition: `left ${motion.duration.fast} ${motion.easing.easeOut}`,
              }}
            />
          </div>
        </div>
        <div>
          {label && (
            <Label
              htmlFor={id}
              style={{ cursor: props.disabled ? 'not-allowed' : 'pointer', marginBottom: 0 }}
            >
              {label}
            </Label>
          )}
          {description && (
            <p
              id={`${id}-desc`}
              style={{
                fontSize: typography.fontSize.sm,
                color: 'rgba(16, 42, 114, 0.75)',
                marginTop: spacing[1],
              }}
            >
              {description}
            </p>
          )}
        </div>
      </div>
    );
  }
);

Switch.displayName = 'Switch';

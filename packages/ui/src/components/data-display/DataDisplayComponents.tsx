/**
 * InnovaSci Open Academy Data Display Components
 * Table, Badge, Avatar, Stat, Progress, Timeline, Accordion
 */

import React, { forwardRef } from 'react';
import { cn } from '../../utils';
import { colours, borderRadius, spacing, motion, typography, shadows } from '../../tokens';

// ============================================================
// TABLE
// ============================================================

export interface Column<T> {
  key: string;
  header: string;
  render?: (row: T, index: number) => React.ReactNode;
  width?: string;
  align?: 'left' | 'center' | 'right';
  sortable?: boolean;
}

export interface TableProps<T> {
  columns: Column<T>[];
  data: T[];
  keyExtractor: (row: T) => string;
  onRowClick?: (row: T) => void;
  loading?: boolean;
  emptyMessage?: string;
  striped?: boolean;
  hoverable?: boolean;
  className?: string;
}

export function Table<T>({
  columns,
  data,
  keyExtractor,
  onRowClick,
  loading = false,
  emptyMessage = 'No data available',
  striped = true,
  hoverable = true,
  className,
}: TableProps<T>) {
  return (
    <div
      className={cn('table-container', className)}
      style={{
        overflowX: 'auto',
        borderRadius: borderRadius.xl,
        border: `1px solid rgba(16, 42, 114, 0.1)`,
        backgroundColor: colours.white,
      }}
    >
      {loading ? (
        <div style={{ padding: spacing[8], textAlign: 'center', color: 'rgba(16, 42, 114, 0.5)' }}>
          <div
            className="animate-spin"
            style={{
              width: 32,
              height: 32,
              border: `3px solid ${colours.deepBlue}`,
              borderTopColor: 'transparent',
              borderRadius: '50%',
              margin: '0 auto',
              animation: 'spin 1s linear infinite',
            }}
          />
          <p style={{ marginTop: spacing[3] }}>Loading...</p>
        </div>
      ) : data.length === 0 ? (
        <div style={{ padding: spacing[8], textAlign: 'center', color: 'rgba(16, 42, 114, 0.5)' }}>
          {emptyMessage}
        </div>
      ) : (
        <table
          style={{ width: '100%', borderCollapse: 'collapse', fontSize: typography.fontSize.sm }}
        >
          <thead>
            <tr
              style={{
                backgroundColor: 'rgba(16, 42, 114, 0.03)',
                borderBottom: `1px solid rgba(16, 42, 114, 0.1)`,
              }}
            >
              {columns.map(column => (
                <th
                  key={column.key}
                  style={{
                    padding: `${spacing[3]} ${spacing[4]}`,
                    textAlign: column.align || 'left',
                    fontFamily: typography.fontFamily.sans.join(', '),
                    fontWeight: 600,
                    fontSize: typography.fontSize.xs,
                    color: 'rgba(16, 42, 114, 0.7)',
                    textTransform: 'uppercase',
                    letterSpacing: '0.05em',
                    whiteSpace: 'nowrap',
                    width: column.width,
                  }}
                >
                  {column.header}
                </th>
              ))}
            </tr>
          </thead>
          <tbody>
            {data.map((row, rowIndex) => (
              <tr
                key={keyExtractor(row)}
                style={{
                  borderBottom:
                    rowIndex < data.length - 1 ? `1px solid rgba(16, 42, 114, 0.05)` : 'none',
                  backgroundColor:
                    striped && rowIndex % 2 === 1 ? 'rgba(16, 42, 114, 0.02)' : 'transparent',
                  cursor: onRowClick ? 'pointer' : 'default',
                  transition: hoverable
                    ? `background-color ${motion.duration.fast} ${motion.easing.easeOut}`
                    : 'none',
                }}
                onClick={() => onRowClick?.(row)}
                onMouseOver={e => {
                  if (hoverable && !striped)
                    e.currentTarget.style.backgroundColor = 'rgba(16, 42, 114, 0.03)';
                }}
                onMouseOut={e => {
                  if (hoverable)
                    e.currentTarget.style.backgroundColor =
                      striped && rowIndex % 2 === 1 ? 'rgba(16, 42, 114, 0.02)' : 'transparent';
                }}
              >
                {columns.map(column => (
                  <td
                    key={column.key}
                    style={{
                      padding: `${spacing[3]} ${spacing[4]}`,
                      textAlign: column.align || 'left',
                      fontFamily: typography.fontFamily.sans.join(', '),
                      fontSize: typography.fontSize.sm,
                      color: colours.darkNavy,
                      verticalAlign: 'middle',
                    }}
                  >
                    {column.render
                      ? column.render(row, rowIndex)
                      : String((row as Record<string, unknown>)[column.key] ?? '')}
                  </td>
                ))}
              </tr>
            ))}
          </tbody>
        </table>
      )}
    </div>
  );
}

// ============================================================
// BADGE / STATUS CHIP
// ============================================================

export type BadgeVariant = 'default' | 'success' | 'warning' | 'error' | 'info' | 'ai' | 'neutral';

export interface BadgeProps {
  children: React.ReactNode;
  variant?: BadgeVariant;
  size?: 'sm' | 'md' | 'lg';
  dot?: boolean;
  className?: string;
}

const variantStyles: Record<BadgeVariant, { bg: string; text: string; dotColor: string }> = {
  default: { bg: 'rgba(3, 93, 247, 0.1)', text: colours.deepBlue, dotColor: colours.deepBlue },
  success: { bg: 'rgba(3, 93, 247, 0.1)', text: colours.deepBlue, dotColor: colours.deepBlue },
  warning: { bg: 'rgba(120, 10, 250, 0.1)', text: colours.purple, dotColor: colours.purple },
  error: { bg: 'rgba(3, 93, 247, 0.1)', text: colours.deepBlue, dotColor: colours.deepBlue },
  info: { bg: 'rgba(6, 127, 242, 0.1)', text: colours.deepBlue, dotColor: colours.deepBlue },
  ai: { bg: 'rgba(58, 49, 248, 0.1)', text: colours.electricBlue, dotColor: colours.electricBlue },
  neutral: { bg: 'rgba(16, 42, 114, 0.1)', text: colours.darkNavy, dotColor: colours.darkNavy },
};

const sizeStyles = {
  sm: { padding: `${spacing[1]} ${spacing[2]}`, fontSize: typography.fontSize.xs, gap: spacing[1] },
  md: { padding: `${spacing[2]} ${spacing[3]}`, fontSize: typography.fontSize.sm, gap: spacing[2] },
  lg: {
    padding: `${spacing[2]} ${spacing[4]}`,
    fontSize: typography.fontSize.base,
    gap: spacing[2],
  },
};

export const Badge: React.FC<BadgeProps> = ({
  children,
  variant = 'default',
  size = 'md',
  dot = false,
  className,
}) => {
  const { bg, text, dotColor } = variantStyles[variant];
  const sizes = sizeStyles[size];

  return (
    <span
      className={cn('badge', className)}
      style={{
        display: 'inline-flex',
        alignItems: 'center',
        gap: sizes.gap,
        backgroundColor: bg,
        color: text,
        fontFamily: typography.fontFamily.sans.join(', '),
        fontWeight: 600,
        fontSize: sizes.fontSize,
        borderRadius: borderRadius.full,
        padding: sizes.padding,
        lineHeight: 1,
      }}
    >
      {dot && (
        <span
          style={{
            width: 6,
            height: 6,
            borderRadius: '50%',
            backgroundColor: dotColor,
            flexShrink: 0,
          }}
        />
      )}
      {children}
    </span>
  );
};

// ============================================================
// AVATAR
// ============================================================

export interface AvatarProps {
  src?: string;
  alt?: string;
  name?: string;
  size?: 'xs' | 'sm' | 'md' | 'lg' | 'xl';
  shape?: 'circle' | 'square';
  className?: string;
}

const sizeMap = {
  xs: 24,
  sm: 32,
  md: 40,
  lg: 56,
  xl: 80,
};

export const Avatar: React.FC<AvatarProps> = ({
  src,
  alt,
  name,
  size = 'md',
  shape = 'circle',
  className,
}) => {
  const dimension = sizeMap[size];
  const fontSizeMap = { xs: 8, sm: 10, md: 14, lg: 18, xl: 28 };

  const initials = name
    ? name
        .split(' ')
        .map(n => n[0])
        .join('')
        .toUpperCase()
        .slice(0, 2)
    : '?';

  return (
    <div
      className={cn('avatar', className)}
      style={{
        width: dimension,
        height: dimension,
        borderRadius: shape === 'circle' ? '50%' : borderRadius.lg,
        overflow: 'hidden',
        display: 'inline-flex',
        alignItems: 'center',
        justifyContent: 'center',
        backgroundColor: 'rgba(16, 42, 114, 0.1)',
        color: colours.darkNavy,
        fontFamily: typography.fontFamily.sans.join(', '),
        fontWeight: 600,
        fontSize: fontSizeMap[size],
        flexShrink: 0,
      }}
    >
      {src ? (
        <img
          src={src}
          alt={alt || name || 'Avatar'}
          style={{ width: '100%', height: '100%', objectFit: 'cover' }}
        />
      ) : (
        initials
      )}
    </div>
  );
};

// ============================================================
// STAT / METRIC CARD
// ============================================================

export interface StatProps {
  label: string;
  value: string | number;
  change?: { value: number; label: string; positive?: boolean };
  icon?: React.ReactNode;
  trend?: 'up' | 'down' | 'neutral';
  className?: string;
}

export const Stat: React.FC<StatProps> = ({ label, value, change, icon, trend, className }) => (
  <div
    className={cn('stat', className)}
    style={{
      padding: spacing[6],
      backgroundColor: colours.white,
      borderRadius: borderRadius.xl,
      border: `1px solid rgba(16, 42, 114, 0.1)`,
    }}
  >
    <div
      style={{
        display: 'flex',
        alignItems: 'flex-start',
        justifyContent: 'space-between',
        gap: spacing[4],
      }}
    >
      <div>
        <p
          style={{
            fontSize: typography.fontSize.xs,
            fontWeight: 600,
            color: 'rgba(16, 42, 114, 0.6)',
            textTransform: 'uppercase',
            letterSpacing: '0.05em',
            margin: 0,
          }}
        >
          {label}
        </p>
        <p
          style={{
            fontFamily: typography.fontFamily.display.join(', '),
            fontSize: typography.fontSize['4xl'],
            fontWeight: 700,
            color: colours.darkNavy,
            margin: `${spacing[2]} 0 0 0`,
            lineHeight: 1,
          }}
        >
          {value}
        </p>
        {change && (
          <div
            style={{
              display: 'flex',
              alignItems: 'center',
              gap: spacing[1],
              marginTop: spacing[2],
            }}
          >
            <span
              style={{
                fontSize: typography.fontSize.sm,
                fontWeight: 600,
                color: change.positive !== false ? colours.deepBlue : colours.deepBlue, // Per rules: status never colour alone
                display: 'flex',
                alignItems: 'center',
                gap: spacing[1],
              }}
            >
              {trend === 'up' && (
                <svg
                  width="14"
                  height="14"
                  viewBox="0 0 24 24"
                  fill="none"
                  stroke="currentColor"
                  strokeWidth="2"
                >
                  <path d="M18 15l-6-6-6 6" />
                </svg>
              )}
              {trend === 'down' && (
                <svg
                  width="14"
                  height="14"
                  viewBox="0 0 24 24"
                  fill="none"
                  stroke="currentColor"
                  strokeWidth="2"
                >
                  <path d="M6 9l6 6 6-6" />
                </svg>
              )}
              {change.value >= 0 ? '+' : ''}
              {change.value}%
            </span>
            <span style={{ fontSize: typography.fontSize.sm, color: 'rgba(16, 42, 114, 0.6)' }}>
              {change.label}
            </span>
          </div>
        )}
      </div>
      {icon && <div style={{ color: 'rgba(16, 42, 114, 0.3)', flexShrink: 0 }}>{icon}</div>}
    </div>
  </div>
);

// ============================================================
// PROGRESS BAR
// ============================================================

export interface ProgressProps {
  value: number;
  max?: number;
  label?: string;
  showValue?: boolean;
  size?: 'sm' | 'md' | 'lg';
  variant?: 'default' | 'success' | 'warning' | 'error';
  className?: string;
}

const progressVariantColors = {
  default: colours.deepBlue,
  success: colours.deepBlue,
  warning: colours.purple,
  error: colours.deepBlue,
};

const progressSizeStyles = {
  sm: { height: 4, borderRadius: 2, fontSize: typography.fontSize.xs },
  md: { height: 8, borderRadius: 4, fontSize: typography.fontSize.sm },
  lg: { height: 12, borderRadius: 6, fontSize: typography.fontSize.base },
};

export const Progress: React.FC<ProgressProps> = ({
  value,
  max = 100,
  label,
  showValue = true,
  size = 'md',
  variant = 'default',
  className,
}) => {
  const percentage = Math.min(Math.max((value / max) * 100, 0), 100);
  const color = progressVariantColors[variant];
  const sizes = progressSizeStyles[size];

  return (
    <div className={cn('progress', className)} style={{ width: '100%' }}>
      {(label || showValue) && (
        <div style={{ display: 'flex', justifyContent: 'space-between', marginBottom: spacing[1] }}>
          {label && (
            <span style={{ fontSize: sizes.fontSize, fontWeight: 500, color: colours.darkNavy }}>
              {label}
            </span>
          )}
          {showValue && (
            <span style={{ fontSize: sizes.fontSize, fontWeight: 600, color: color }}>
              {Math.round(percentage)}%
            </span>
          )}
        </div>
      )}
      <div
        style={{
          width: '100%',
          height: sizes.height,
          backgroundColor: 'rgba(16, 42, 114, 0.1)',
          borderRadius: sizes.borderRadius,
          overflow: 'hidden',
        }}
      >
        <div
          style={{
            width: `${percentage}%`,
            height: '100%',
            backgroundColor: color,
            borderRadius: sizes.borderRadius,
            transition: `width ${motion.duration.slow} ${motion.easing.easeOut}`,
          }}
          role="progressbar"
          aria-valuenow={value}
          aria-valuemin={0}
          aria-valuemax={max}
          aria-label={label}
        />
      </div>
    </div>
  );
};

// ============================================================
// TIMELINE
// ============================================================

export interface TimelineItem {
  id: string;
  title: string;
  description?: string;
  timestamp: Date | string;
  icon?: React.ReactNode;
  variant?: 'default' | 'success' | 'warning' | 'error';
  meta?: React.ReactNode;
}

export interface TimelineProps {
  items: TimelineItem[];
  orientation?: 'vertical' | 'horizontal';
  className?: string;
}

const timelineVariantColors = {
  default: colours.deepBlue,
  success: colours.deepBlue,
  warning: colours.purple,
  error: colours.deepBlue,
};

export const Timeline: React.FC<TimelineProps> = ({
  items,
  orientation = 'vertical',
  className,
}) => {
  if (orientation === 'horizontal') {
    // Horizontal timeline implementation
    return (
      <div
        className={cn('timeline timeline-horizontal', className)}
        style={{ overflowX: 'auto', padding: spacing[4] }}
      >
        <div style={{ display: 'flex', gap: spacing[8], minWidth: 'max-content' }}>
          {items.map((item, index) => (
            <div
              key={item.id}
              style={{ flexShrink: 0, textAlign: 'center', position: 'relative', width: 200 }}
            >
              {/* Connecting line */}
              {index < items.length - 1 && (
                <div
                  style={{
                    position: 'absolute',
                    top: 20,
                    left: '50%',
                    right: '-50%',
                    height: 2,
                    backgroundColor: 'rgba(16, 42, 114, 0.1)',
                    zIndex: 0,
                  }}
                />
              )}
              <div
                style={{
                  position: 'relative',
                  zIndex: 1,
                  width: 40,
                  height: 40,
                  borderRadius: '50%',
                  margin: '0 auto',
                  backgroundColor: timelineVariantColors[item.variant || 'default'],
                  display: 'flex',
                  alignItems: 'center',
                  justifyContent: 'center',
                  color: colours.white,
                }}
              >
                {item.icon}
              </div>
              <div style={{ marginTop: spacing[3] }}>
                <p
                  style={{
                    fontWeight: 600,
                    fontSize: typography.fontSize.sm,
                    color: colours.darkNavy,
                    margin: 0,
                  }}
                >
                  {item.title}
                </p>
                {item.description && (
                  <p
                    style={{
                      fontSize: typography.fontSize.xs,
                      color: 'rgba(16, 42, 114, 0.6)',
                      margin: `${spacing[1]} 0 0 0`,
                    }}
                  >
                    {item.description}
                  </p>
                )}
                <p
                  style={{
                    fontSize: typography.fontSize.xs,
                    color: 'rgba(16, 42, 114, 0.5)',
                    margin: `${spacing[2]} 0 0 0`,
                  }}
                >
                  {new Date(item.timestamp).toLocaleDateString()}
                </p>
              </div>
            </div>
          ))}
        </div>
      </div>
    );
  }

  return (
    <div className={cn('timeline timeline-vertical', className)}>
      {items.map((item, index) => (
        <div
          key={item.id}
          style={{
            display: 'flex',
            gap: spacing[4],
            position: 'relative',
            paddingBottom: index < items.length - 1 ? spacing[8] : 0,
          }}
        >
          {/* Timeline line */}
          <div
            style={{
              position: 'relative',
              flexShrink: 0,
              display: 'flex',
              flexDirection: 'column',
              alignItems: 'center',
            }}
          >
            {/* Dot */}
            <div
              style={{
                width: 16,
                height: 16,
                borderRadius: '50%',
                backgroundColor: timelineVariantColors[item.variant || 'default'],
                border: `3px solid ${colours.white}`,
                boxShadow: shadows.sm,
                zIndex: 1,
                display: 'flex',
                alignItems: 'center',
                justifyContent: 'center',
              }}
            >
              {item.icon && <span style={{ width: 8, height: 8 }}>{item.icon}</span>}
            </div>
            {/* Connecting line */}
            {index < items.length - 1 && (
              <div
                style={{
                  width: 2,
                  flex: 1,
                  backgroundColor: 'rgba(16, 42, 114, 0.1)',
                  marginTop: spacing[2],
                }}
              />
            )}
          </div>

          {/* Content */}
          <div style={{ flex: 1, paddingTop: spacing[1] }}>
            <div
              style={{
                display: 'flex',
                alignItems: 'flex-start',
                justifyContent: 'space-between',
                gap: spacing[4],
              }}
            >
              <div>
                <p
                  style={{
                    fontWeight: 600,
                    fontSize: typography.fontSize.base,
                    color: colours.darkNavy,
                    margin: 0,
                  }}
                >
                  {item.title}
                </p>
                {item.description && (
                  <p
                    style={{
                      fontSize: typography.fontSize.sm,
                      color: 'rgba(16, 42, 114, 0.6)',
                      margin: `${spacing[1]} 0 0 0`,
                    }}
                  >
                    {item.description}
                  </p>
                )}
                {item.meta && <div style={{ marginTop: spacing[2] }}>{item.meta}</div>}
              </div>
              <time
                style={{
                  fontSize: typography.fontSize.sm,
                  color: 'rgba(16, 42, 114, 0.5)',
                  whiteSpace: 'nowrap',
                  flexShrink: 0,
                }}
              >
                {new Date(item.timestamp).toLocaleDateString(undefined, {
                  year: 'numeric',
                  month: 'long',
                  day: 'numeric',
                  hour: '2-digit',
                  minute: '2-digit',
                })}
              </time>
            </div>
          </div>
        </div>
      ))}
    </div>
  );
};

// ============================================================
// ACCORDION
// ============================================================

export interface AccordionItem {
  id: string;
  title: string;
  content: React.ReactNode;
  disabled?: boolean;
}

export interface AccordionProps {
  items: AccordionItem[];
  allowMultiple?: boolean;
  defaultOpen?: string[];
  className?: string;
  onChange?: (openIds: string[]) => void;
}

export const Accordion: React.FC<AccordionProps> = ({
  items,
  allowMultiple = false,
  defaultOpen = [],
  className,
  onChange,
}) => {
  const [openIds, setOpenIds] = React.useState<string[]>(defaultOpen);

  const toggle = (id: string) => {
    setOpenIds(prev => {
      const isOpen = prev.includes(id);
      let next: string[];
      if (isOpen) {
        next = prev.filter(i => i !== id);
      } else {
        next = allowMultiple ? [...prev, id] : [id];
      }
      onChange?.(next);
      return next;
    });
  };

  return (
    <div
      className={cn('accordion', className)}
      style={{
        border: `1px solid rgba(16, 42, 114, 0.1)`,
        borderRadius: borderRadius.xl,
        overflow: 'hidden',
        backgroundColor: colours.white,
      }}
    >
      {items.map((item, index) => (
        <div
          key={item.id}
          style={{ borderTop: index > 0 ? `1px solid rgba(16, 42, 114, 0.1)` : 'none' }}
        >
          <button
            type="button"
            disabled={item.disabled}
            onClick={() => toggle(item.id)}
            aria-expanded={openIds.includes(item.id)}
            aria-controls={`${item.id}-content`}
            id={`${item.id}-trigger`}
            style={{
              width: '100%',
              display: 'flex',
              alignItems: 'center',
              justifyContent: 'space-between',
              padding: spacing[4],
              backgroundColor: 'transparent',
              border: 'none',
              textAlign: 'left',
              cursor: item.disabled ? 'not-allowed' : 'pointer',
              fontFamily: typography.fontFamily.sans.join(', '),
              fontSize: typography.fontSize.base,
              fontWeight: 500,
              color: item.disabled ? 'rgba(16, 42, 114, 0.4)' : colours.darkNavy,
              opacity: item.disabled ? 0.5 : 1,
            }}
          >
            <span>{item.title}</span>
            <svg
              width="20"
              height="20"
              viewBox="0 0 24 24"
              fill="none"
              stroke="currentColor"
              strokeWidth="2"
              style={{
                transition: `transform ${motion.duration.fast} ${motion.easing.easeOut}`,
                transform: openIds.includes(item.id) ? 'rotate(180deg)' : 'rotate(0deg)',
                color: 'rgba(16, 42, 114, 0.5)',
                flexShrink: 0,
              }}
              aria-hidden="true"
            >
              <path d="M6 9l6 6 6-6" />
            </svg>
          </button>
          <div
            id={`${item.id}-content`}
            role="region"
            aria-labelledby={`${item.id}-trigger`}
            style={{
              overflow: 'hidden',
              maxHeight: openIds.includes(item.id) ? '500px' : 0,
              transition: `max-height ${motion.duration.normal} ${motion.easing.easeOut}, padding ${motion.duration.fast} ${motion.easing.easeOut}`,
              padding: openIds.includes(item.id)
                ? `0 ${spacing[4]} ${spacing[4]} ${spacing[4]}`
                : `0 ${spacing[4]}`,
              opacity: openIds.includes(item.id) ? 1 : 0,
            }}
          >
            {item.content}
          </div>
        </div>
      ))}
    </div>
  );
};

/**
 * InnovaSci Open Academy Navigation Components
 * Nav, Breadcrumb, Tabs, Pagination, Stepper
 */

import React, { forwardRef, useState } from 'react';
import { cn } from '../../utils';
import { colours, borderRadius, spacing, motion, typography, shadows } from '../../tokens';
import { Button } from '../layout/LayoutComponents';

// ============================================================
// BREADCRUMB
// ============================================================

export interface BreadcrumbItem {
  label: string;
  href?: string;
  current?: boolean;
}

export interface BreadcrumbProps {
  items: BreadcrumbItem[];
  separator?: React.ReactNode;
  className?: string;
}

export const Breadcrumb: React.FC<BreadcrumbProps> = ({ items, separator = '/', className }) => (
  <nav
    className={cn('breadcrumb', className)}
    aria-label="Breadcrumb"
    style={{ fontSize: typography.fontSize.sm }}
  >
    <ol
      style={{
        display: 'flex',
        flexWrap: 'wrap',
        alignItems: 'center',
        gap: spacing[2],
        listStyle: 'none',
        padding: 0,
        margin: 0,
      }}
    >
      {items.map((item, index) => (
        <li key={item.label} style={{ display: 'flex', alignItems: 'center', gap: spacing[2] }}>
          {index > 0 && (
            <span style={{ color: 'rgba(16, 42, 114, 0.4)', fontWeight: 500 }} aria-hidden="true">
              {separator}
            </span>
          )}
          {item.current ? (
            <span style={{ color: colours.darkNavy, fontWeight: 500 }} aria-current="page">
              {item.label}
            </span>
          ) : item.href ? (
            <a
              href={item.href}
              style={{
                color: colours.deepBlue,
                textDecoration: 'none',
                fontWeight: 500,
                transition: `color ${motion.duration.fast} ${motion.easing.easeOut}`,
              }}
              onMouseOver={e => (e.currentTarget.style.color = colours.purple)}
              onMouseOut={e => (e.currentTarget.style.color = colours.deepBlue)}
            >
              {item.label}
            </a>
          ) : (
            <span style={{ color: 'rgba(16, 42, 114, 0.5)' }}>{item.label}</span>
          )}
        </li>
      ))}
    </ol>
  </nav>
);

// ============================================================
// TABS
// ============================================================

export interface TabItem {
  id: string;
  label: string;
  disabled?: boolean;
  icon?: React.ReactNode;
  count?: number;
}

export interface TabsProps {
  tabs: TabItem[];
  activeTab: string;
  onChange: (tabId: string) => void;
  variant?: 'default' | 'pills' | 'underline';
  fullWidth?: boolean;
  className?: string;
}

export const Tabs: React.FC<TabsProps> = ({
  tabs,
  activeTab,
  onChange,
  variant = 'default',
  fullWidth = false,
  className,
}) => {
  const variantStyles = {
    default: {
      container: { borderBottom: `1px solid rgba(16, 42, 114, 0.1)` },
      tab: (isActive: boolean) => ({
        padding: `${spacing[3]} ${spacing[4]}`,
        color: isActive ? colours.deepBlue : 'rgba(16, 42, 114, 0.6)',
        fontWeight: isActive ? 600 : 500,
        borderBottom: isActive ? `2px solid ${colours.deepBlue}` : '2px solid transparent',
        marginBottom: '-1px',
      }),
    },
    pills: {
      container: {
        backgroundColor: 'rgba(16, 42, 114, 0.05)',
        borderRadius: borderRadius.xl,
        padding: spacing[1],
      },
      tab: (isActive: boolean) => ({
        padding: `${spacing[2]} ${spacing[5]}`,
        color: isActive ? colours.white : colours.darkNavy,
        fontWeight: isActive ? 600 : 500,
        backgroundColor: isActive ? colours.deepBlue : 'transparent',
        borderRadius: borderRadius.lg,
      }),
    },
    underline: {
      container: {},
      tab: (isActive: boolean) => ({
        padding: `${spacing[3]} ${spacing[4]}`,
        color: isActive ? colours.deepBlue : 'rgba(16, 42, 114, 0.6)',
        fontWeight: isActive ? 600 : 500,
        position: 'relative',
        '&::after': isActive
          ? {
              content: '""',
              position: 'absolute',
              bottom: '-2px',
              left: '25%',
              right: '25%',
              height: '2px',
              backgroundColor: colours.deepBlue,
            }
          : {},
      }),
    },
  };

  const styles = variantStyles[variant];

  return (
    <div className={cn('tabs', className)} role="tablist">
      <div
        style={{
          display: 'flex',
          gap: variant === 'pills' ? spacing[1] : 0,
          ...styles.container,
          width: fullWidth ? '100%' : 'auto',
        }}
      >
        {tabs.map(tab => (
          <button
            key={tab.id}
            role="tab"
            aria-selected={activeTab === tab.id}
            aria-controls={`${tab.id}-panel`}
            id={`${tab.id}-tab`}
            disabled={tab.disabled}
            onClick={() => !tab.disabled && onChange(tab.id)}
            style={{
              ...Object.fromEntries(
                Object.entries(styles.tab(activeTab === tab.id)).filter(([k]) => !k.startsWith('&'))
              ),
              border: 'none',
              backgroundColor:
                variant === 'pills'
                  ? activeTab === tab.id
                    ? colours.deepBlue
                    : 'transparent'
                  : 'transparent',
              fontFamily: typography.fontFamily.sans.join(', '),
              fontSize: typography.fontSize.sm,
              cursor: tab.disabled ? 'not-allowed' : 'pointer',
              display: 'flex',
              alignItems: 'center',
              gap: spacing[2],
              opacity: tab.disabled ? 0.5 : 1,
              transition: `all ${motion.duration.fast} ${motion.easing.easeOut}`,
              flex: fullWidth && variant !== 'pills' ? 1 : 0,
              justifyContent: fullWidth && variant !== 'pills' ? 'center' : 'flex-start',
            }}
          >
            {tab.icon && <span>{tab.icon}</span>}
            {tab.label}
            {tab.count !== undefined && (
              <span
                style={{
                  fontSize: typography.fontSize.xs,
                  fontWeight: 600,
                  padding: `${spacing[1]} ${spacing[2]}`,
                  borderRadius: borderRadius.full,
                  backgroundColor:
                    activeTab === tab.id ? 'rgba(255,255,255,0.2)' : 'rgba(16, 42, 114, 0.1)',
                  color: activeTab === tab.id ? colours.white : colours.darkNavy,
                }}
              >
                {tab.count}
              </span>
            )}
          </button>
        ))}
      </div>
    </div>
  );
};

export interface TabPanelProps {
  id: string;
  activeTab: string;
  children: React.ReactNode;
  className?: string;
}

export const TabPanel: React.FC<TabPanelProps> = ({ id, activeTab, children, className }) => {
  if (activeTab !== id) return null;

  return (
    <div
      role="tabpanel"
      id={`${id}-panel`}
      aria-labelledby={`${id}-tab`}
      className={cn('tab-panel', className)}
      style={{ animation: `fadeIn ${motion.duration.normal} ${motion.easing.easeOut}` }}
    >
      {children}
    </div>
  );
};

// ============================================================
// PAGINATION
// ============================================================

export interface PaginationProps {
  currentPage: number;
  totalPages: number;
  onPageChange: (page: number) => void;
  showFirstLast?: boolean;
  showPrevNext?: boolean;
  maxVisiblePages?: number;
  className?: string;
}

export const Pagination: React.FC<PaginationProps> = ({
  currentPage,
  totalPages,
  onPageChange,
  showFirstLast = true,
  showPrevNext = true,
  maxVisiblePages = 5,
  className,
}) => {
  if (totalPages <= 1) return null;

  const pages: (number | 'ellipsis')[] = [];
  const halfVisible = Math.floor(maxVisiblePages / 2);

  let start = Math.max(1, currentPage - halfVisible);
  const end = Math.min(totalPages, start + maxVisiblePages - 1);

  if (end - start + 1 < maxVisiblePages) {
    start = Math.max(1, end - maxVisiblePages + 1);
  }

  if (showFirstLast && start > 1) {
    pages.push(1);
    if (start > 2) pages.push('ellipsis');
  }

  for (let i = start; i <= end; i++) {
    pages.push(i);
  }

  if (showFirstLast && end < totalPages) {
    if (end < totalPages - 1) pages.push('ellipsis');
    pages.push(totalPages);
  }

  return (
    <nav
      className={cn('pagination', className)}
      aria-label="Pagination"
      style={{ display: 'flex', alignItems: 'center', gap: spacing[1] }}
    >
      {showPrevNext && (
        <Button
          variant="outline"
          size="sm"
          onClick={() => onPageChange(currentPage - 1)}
          disabled={currentPage === 1}
          aria-label="Previous page"
        >
          <svg
            width="16"
            height="16"
            viewBox="0 0 24 24"
            fill="none"
            stroke="currentColor"
            strokeWidth="2"
            aria-hidden="true"
          >
            <path d="M15 18l-6-6 6-6" />
          </svg>
        </Button>
      )}

      {pages.map((page, index) =>
        page === 'ellipsis' ? (
          <span
            key={`ellipsis-${index}`}
            style={{ padding: `${spacing[2]} ${spacing[3]}`, color: 'rgba(16, 42, 114, 0.4)' }}
          >
            …
          </span>
        ) : (
          <Button
            key={page}
            variant={currentPage === page ? 'primary' : 'outline'}
            size="sm"
            onClick={() => onPageChange(page)}
            style={{ minWidth: '40px' }}
          >
            {page}
          </Button>
        )
      )}

      {showPrevNext && (
        <Button
          variant="outline"
          size="sm"
          onClick={() => onPageChange(currentPage + 1)}
          disabled={currentPage === totalPages}
          aria-label="Next page"
        >
          <svg
            width="16"
            height="16"
            viewBox="0 0 24 24"
            fill="none"
            stroke="currentColor"
            strokeWidth="2"
            aria-hidden="true"
          >
            <path d="M9 18l6-6-6-6" />
          </svg>
        </Button>
      )}
    </nav>
  );
};

// ============================================================
// STEPPER
// ============================================================

export interface StepperStep {
  id: string;
  label: string;
  description?: string;
  completed?: boolean;
  current?: boolean;
  error?: boolean;
  disabled?: boolean;
}

export interface StepperProps {
  steps: StepperStep[];
  orientation?: 'horizontal' | 'vertical';
  className?: string;
}

export const Stepper: React.FC<StepperProps> = ({
  steps,
  orientation = 'horizontal',
  className,
}) => {
  const flexDirection = orientation === 'vertical' ? 'column' : 'row';
  return (
    <div className={cn('stepper', className)} role="navigation" aria-label="Step progress">
      <ol style={{ display: 'flex', flexDirection, listStyle: 'none', padding: 0, margin: 0 }}>
        {steps.map((step, index) => {
          const isLast = index === steps.length - 1;
          const isCompleted = step.completed;
          const isCurrent = step.current;
          const hasError = step.error;

          const stepColor = hasError
            ? colours.deepBlue
            : isCompleted || isCurrent
              ? colours.deepBlue
              : 'rgba(16, 42, 114, 0.2)';

          const stepTextColor = hasError
            ? colours.deepBlue
            : isCompleted || isCurrent
              ? colours.deepBlue
              : 'rgba(16, 42, 114, 0.5)';

          return (
            <li
              key={step.id}
              style={{
                display: 'flex',
                flexDirection: orientation === 'horizontal' ? 'column' : 'row',
                alignItems: 'center',
                flex: 1,
                position: 'relative',
              }}
            >
              {/* Connecting line */}
              {!isLast && orientation === 'horizontal' && (
                <div
                  style={{
                    position: 'absolute',
                    top: 12,
                    left: '50%',
                    right: '-50%',
                    height: 2,
                    backgroundColor: step.completed ? colours.deepBlue : 'rgba(16, 42, 114, 0.1)',
                    zIndex: 0,
                  }}
                />
              )}
              {!isLast && orientation === 'vertical' && (
                <div
                  style={{
                    position: 'absolute',
                    top: '100%',
                    left: 12,
                    bottom: '-100%',
                    width: 2,
                    backgroundColor: step.completed ? colours.deepBlue : 'rgba(16, 42, 114, 0.1)',
                    zIndex: 0,
                  }}
                />
              )}

              {/* Step circle */}
              <div
                style={{
                  position: 'relative',
                  zIndex: 1,
                  width: 24,
                  height: 24,
                  borderRadius: '50%',
                  border: `2px solid ${stepColor}`,
                  backgroundColor: isCompleted || isCurrent ? stepColor : colours.white,
                  display: 'flex',
                  alignItems: 'center',
                  justifyContent: 'center',
                  transition: `all ${motion.duration.normal} ${motion.easing.easeOut}`,
                }}
              >
                {isCompleted ? (
                  <svg
                    width="14"
                    height="14"
                    viewBox="0 0 24 24"
                    fill="none"
                    stroke="white"
                    strokeWidth="3"
                    strokeLinecap="round"
                    strokeLinejoin="round"
                  >
                    <polyline points="20 6 9 17 4 12" />
                  </svg>
                ) : hasError ? (
                  <svg
                    width="14"
                    height="14"
                    viewBox="0 0 24 24"
                    fill="none"
                    stroke="currentColor"
                    strokeWidth="2"
                  >
                    <circle cx="12" cy="12" r="10" />
                    <line x1="12" y1="8" x2="12" y2="12" />
                    <line x1="12" y1="16" x2="12.01" y2="16" />
                  </svg>
                ) : (
                  <span
                    style={{
                      fontSize: typography.fontSize.xs,
                      fontWeight: 600,
                      color: stepTextColor,
                    }}
                  >
                    {index + 1}
                  </span>
                )}
              </div>

              {/* Step content */}
              <div
                style={{
                  marginTop: orientation === 'horizontal' ? spacing[3] : 0,
                  marginLeft: orientation === 'vertical' ? spacing[4] : 0,
                  textAlign: orientation === 'horizontal' ? 'center' : 'left',
                  flex: 1,
                }}
              >
                <div
                  style={{
                    fontFamily: typography.fontFamily.sans.join(', '),
                    fontWeight: isCurrent ? 600 : 500,
                    fontSize: typography.fontSize.sm,
                    color: stepTextColor,
                  }}
                >
                  {step.label}
                </div>
                {step.description && (
                  <div
                    style={{
                      fontSize: typography.fontSize.xs,
                      color: 'rgba(16, 42, 114, 0.5)',
                      marginTop: spacing[1],
                    }}
                  >
                    {step.description}
                  </div>
                )}
              </div>
            </li>
          );
        })}
      </ol>
    </div>
  );
};

// ============================================================
// DROPDOWN MENU
// ============================================================

export interface DropdownItem {
  label: string;
  onClick?: () => void;
  href?: string;
  disabled?: boolean;
  danger?: boolean;
  icon?: React.ReactNode;
  divider?: boolean;
}

export interface DropdownProps {
  trigger: React.ReactNode;
  items: DropdownItem[];
  align?: 'left' | 'right';
  className?: string;
}

export const Dropdown: React.FC<DropdownProps> = ({
  trigger,
  items,
  align = 'right',
  className,
}) => {
  const [open, setOpen] = useState(false);
  const triggerRef = React.useRef<HTMLButtonElement>(null);
  const menuRef = React.useRef<HTMLDivElement>(null);

  React.useEffect(() => {
    const handleClickOutside = (event: MouseEvent) => {
      if (
        triggerRef.current?.contains(event.target as Node) ||
        menuRef.current?.contains(event.target as Node)
      )
        return;
      setOpen(false);
    };

    document.addEventListener('mousedown', handleClickOutside);
    return () => document.removeEventListener('mousedown', handleClickOutside);
  }, []);

  return (
    <div
      className={cn('dropdown', className)}
      style={{ position: 'relative', display: 'inline-block' }}
    >
      <button
        ref={triggerRef}
        type="button"
        onClick={() => setOpen(!open)}
        aria-expanded={open}
        aria-haspopup="true"
        style={{ background: 'none', border: 'none', padding: 0, cursor: 'pointer' }}
      >
        {trigger}
      </button>

      {open && (
        <div
          ref={menuRef}
          role="menu"
          style={{
            position: 'absolute',
            top: '100%',
            [align]: spacing[1],
            zIndex: 1500,
            minWidth: 200,
            backgroundColor: colours.white,
            borderRadius: borderRadius.lg,
            boxShadow: shadows.lg,
            border: `1px solid rgba(16, 42, 114, 0.1)`,
            padding: spacing[2],
            animation: `fadeIn ${motion.duration.fast} ${motion.easing.easeOut}`,
          }}
        >
          {items.map((item, index) =>
            item.divider ? (
              <Divider key={`divider-${index}`} />
            ) : (
              <button
                key={item.label}
                role="menuitem"
                disabled={item.disabled}
                onClick={() => {
                  item.onClick?.();
                  if (!item.href) setOpen(false);
                }}
                style={{
                  width: '100%',
                  display: 'flex',
                  alignItems: 'center',
                  gap: spacing[3],
                  padding: `${spacing[2]} ${spacing[3]}`,
                  borderRadius: borderRadius.md,
                  border: 'none',
                  backgroundColor: 'transparent',
                  color: item.danger ? colours.deepBlue : colours.darkNavy,
                  fontFamily: typography.fontFamily.sans.join(', '),
                  fontSize: typography.fontSize.sm,
                  fontWeight: 500,
                  textAlign: 'left',
                  cursor: item.disabled ? 'not-allowed' : 'pointer',
                  opacity: item.disabled ? 0.5 : 1,
                  transition: `background-color ${motion.duration.fast} ${motion.easing.easeOut}`,
                }}
                onMouseOver={e => {
                  if (!item.disabled)
                    e.currentTarget.style.backgroundColor = 'rgba(16, 42, 114, 0.05)';
                }}
                onMouseOut={e => {
                  e.currentTarget.style.backgroundColor = 'transparent';
                }}
              >
                {item.icon && <span style={{ flexShrink: 0 }}>{item.icon}</span>}
                <span style={{ flex: 1 }}>{item.label}</span>
              </button>
            )
          )}
        </div>
      )}
    </div>
  );
};

// Re-export Divider from layout
import { Divider } from '../layout/LayoutComponents';

/**
 * InnovaSci Open Academy Feedback Components
 * Alert, Toast, Modal, Dialog, Tooltip, Popover, Skeleton
 */

import React, { forwardRef, useEffect, useState } from 'react';
import { createPortal } from 'react-dom';
import { cn } from '../../utils';
import { colours, borderRadius, spacing, motion, typography, shadows, zIndex } from '../../tokens';
import { Button } from '../layout/LayoutComponents';

// ============================================================
// ALERT
// ============================================================

export type AlertVariant = 'info' | 'success' | 'warning' | 'error' | 'neutral';

const alertStyles: Record<
  AlertVariant,
  { bg: string; border: string; text: string; iconColor: string }
> = {
  info: {
    bg: 'rgba(6, 127, 242, 0.1)',
    border: colours.blue,
    text: colours.blue,
    iconColor: colours.blue,
  },
  success: {
    bg: 'rgba(3, 93, 247, 0.1)',
    border: colours.deepBlue,
    text: colours.deepBlue,
    iconColor: colours.deepBlue,
  },
  warning: {
    bg: 'rgba(120, 10, 250, 0.1)',
    border: colours.purple,
    text: colours.purple,
    iconColor: colours.purple,
  },
  error: {
    bg: 'rgba(3, 93, 247, 0.1)',
    border: colours.deepBlue,
    text: colours.deepBlue,
    iconColor: colours.deepBlue,
  },
  neutral: {
    bg: 'rgba(16, 42, 114, 0.05)',
    border: 'rgba(16, 42, 114, 0.1)',
    text: colours.darkNavy,
    iconColor: colours.darkNavy,
  },
};

const alertIcons: Record<AlertVariant, React.ReactNode> = {
  info: (
    <svg
      width="20"
      height="20"
      viewBox="0 0 24 24"
      fill="none"
      stroke="currentColor"
      strokeWidth="2"
    >
      <circle cx="12" cy="12" r="10" />
      <path d="M12 16v-4" />
      <path d="M12 8h.01" />
    </svg>
  ),
  success: (
    <svg
      width="20"
      height="20"
      viewBox="0 0 24 24"
      fill="none"
      stroke="currentColor"
      strokeWidth="2"
    >
      <path d="M22 11.08V12a10 10 0 1 1-5.93-9.14" />
      <polyline points="22 4 12 14.01 9 11.01" />
    </svg>
  ),
  warning: (
    <svg
      width="20"
      height="20"
      viewBox="0 0 24 24"
      fill="none"
      stroke="currentColor"
      strokeWidth="2"
    >
      <path d="M10.29 3.86L1.82 18a2 2 0 0 0 1.71 3h16.94a2 2 0 0 0 1.71-3L13.71 3.86a2 2 0 0 0-3.42 0z" />
      <line x1="12" y1="9" x2="12" y2="13" />
      <line x1="12" y1="17" x2="12.01" y2="17" />
    </svg>
  ),
  error: (
    <svg
      width="20"
      height="20"
      viewBox="0 0 24 24"
      fill="none"
      stroke="currentColor"
      strokeWidth="2"
    >
      <circle cx="12" cy="12" r="10" />
      <line x1="15" y1="9" x2="9" y2="15" />
      <line x1="9" y1="9" x2="15" y2="15" />
    </svg>
  ),
  neutral: (
    <svg
      width="20"
      height="20"
      viewBox="0 0 24 24"
      fill="none"
      stroke="currentColor"
      strokeWidth="2"
    >
      <circle cx="12" cy="12" r="10" />
      <path d="M12 16v-4" />
      <path d="M12 8h.01" />
    </svg>
  ),
};

export interface AlertProps {
  variant?: AlertVariant;
  title?: string;
  children: React.ReactNode;
  dismissible?: boolean;
  onDismiss?: () => void;
  action?: React.ReactNode;
  className?: string;
}

export const Alert: React.FC<AlertProps> = ({
  variant = 'info',
  title,
  children,
  dismissible = false,
  onDismiss,
  action,
  className,
}) => {
  const { bg, border, text, iconColor } = alertStyles[variant];

  return (
    <div
      className={cn('alert', className)}
      role="alert"
      style={{
        display: 'flex',
        gap: spacing[3],
        padding: spacing[4],
        backgroundColor: bg,
        border: `1px solid ${border}`,
        borderRadius: borderRadius.lg,
        color: text,
      }}
    >
      <div style={{ flexShrink: 0, color: iconColor, display: 'flex', alignItems: 'flex-start' }}>
        {alertIcons[variant]}
      </div>
      <div style={{ flex: 1, minWidth: 0 }}>
        {title && (
          <p
            style={{
              fontWeight: 600,
              fontSize: typography.fontSize.sm,
              margin: 0,
              marginBottom: spacing[1],
            }}
          >
            {title}
          </p>
        )}
        <div style={{ fontSize: typography.fontSize.sm, lineHeight: 1.5 }}>{children}</div>
        {action && <div style={{ marginTop: spacing[3] }}>{action}</div>}
      </div>
      {dismissible && (
        <button
          type="button"
          onClick={onDismiss}
          aria-label="Dismiss"
          style={{
            flexShrink: 0,
            padding: spacing[1],
            backgroundColor: 'transparent',
            border: 'none',
            color: 'rgba(16, 42, 114, 0.5)',
            cursor: 'pointer',
            borderRadius: borderRadius.md,
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'center',
            transition: `background-color ${motion.duration.fast} ${motion.easing.easeOut}`,
          }}
          onMouseOver={e => (e.currentTarget.style.backgroundColor = 'rgba(16, 42, 114, 0.1)')}
          onMouseOut={e => (e.currentTarget.style.backgroundColor = 'transparent')}
        >
          <svg
            width="20"
            height="20"
            viewBox="0 0 24 24"
            fill="none"
            stroke="currentColor"
            strokeWidth="2"
          >
            <line x1="18" y1="6" x2="6" y2="18" />
            <line x1="6" y1="6" x2="18" y2="18" />
          </svg>
        </button>
      )}
    </div>
  );
};

// ============================================================
// TOAST
// ============================================================

export interface Toast {
  id: string;
  variant: AlertVariant;
  title?: string;
  message: React.ReactNode;
  duration?: number;
  action?: React.ReactNode;
}

interface ToastContextValue {
  toasts: Toast[];
  addToast: (toast: Omit<Toast, 'id'>) => string;
  removeToast: (id: string) => void;
}

const ToastContext = React.createContext<ToastContextValue | null>(null);

export function ToastProvider({ children }: { children: React.ReactNode }) {
  const [toasts, setToasts] = useState<Toast[]>([]);

  const addToast = (toast: Omit<Toast, 'id'>) => {
    const id = Math.random().toString(36).substring(2, 11);
    const newToast = { ...toast, id };
    setToasts(prev => [...prev, newToast]);

    if (toast.duration !== 0) {
      setTimeout(() => removeToast(id), toast.duration ?? 5000);
    }

    return id;
  };

  const removeToast = (id: string) => {
    setToasts(prev => prev.filter(t => t.id !== id));
  };

  return (
    <ToastContext.Provider value={{ toasts, addToast, removeToast }}>
      {children}
      <ToastContainer toasts={toasts} onRemove={removeToast} />
    </ToastContext.Provider>
  );
}

export function useToast() {
  const context = React.useContext(ToastContext);
  if (!context) throw new Error('useToast must be used within ToastProvider');
  return context;
}

interface ToastContainerProps {
  toasts: Toast[];
  onRemove: (id: string) => void;
}

const ToastContainer: React.FC<ToastContainerProps> = ({ toasts, onRemove }) => {
  if (toasts.length === 0) return null;

  return (
    <div
      style={{
        position: 'fixed',
        bottom: spacing[6],
        right: spacing[6],
        zIndex: zIndex.toast,
        display: 'flex',
        flexDirection: 'column',
        gap: spacing[3],
        maxWidth: 400,
        pointerEvents: 'none',
      }}
    >
      {toasts.map(toast => (
        <ToastItem key={toast.id} toast={toast} onRemove={onRemove} />
      ))}
    </div>
  );
};

interface ToastItemProps {
  toast: Toast;
  onRemove: (id: string) => void;
}

const ToastItem: React.FC<ToastItemProps> = ({ toast, onRemove }) => {
  const [exiting, setExiting] = useState(false);

  const handleRemove = () => {
    setExiting(true);
    setTimeout(() => onRemove(toast.id), 200);
  };

  useEffect(() => {
    if (toast.duration !== 0) {
      const timer = setTimeout(handleRemove, toast.duration ?? 5000);
      return () => clearTimeout(timer);
    }
  }, [toast]);

  const { bg, border, text, iconColor } = alertStyles[toast.variant];

  return (
    <div
      style={{
        pointerEvents: 'auto',
        display: 'flex',
        gap: spacing[3],
        padding: spacing[4],
        backgroundColor: bg,
        border: `1px solid ${border}`,
        borderRadius: borderRadius.lg,
        boxShadow: shadows.xl,
        color: text,
        animation: exiting
          ? `slideOut ${motion.duration.fast} ${motion.easing.easeOut} forwards`
          : `slideIn ${motion.duration.normal} ${motion.easing.easeOut}`,
      }}
    >
      <div style={{ flexShrink: 0, color: iconColor, display: 'flex', alignItems: 'flex-start' }}>
        {alertIcons[toast.variant]}
      </div>
      <div style={{ flex: 1, minWidth: 0 }}>
        {toast.title && (
          <p
            style={{
              fontWeight: 600,
              fontSize: typography.fontSize.sm,
              margin: 0,
              marginBottom: spacing[1],
            }}
          >
            {toast.title}
          </p>
        )}
        <div style={{ fontSize: typography.fontSize.sm, lineHeight: 1.5 }}>{toast.message}</div>
        {toast.action && <div style={{ marginTop: spacing[3] }}>{toast.action}</div>}
      </div>
      <button
        type="button"
        onClick={handleRemove}
        aria-label="Dismiss"
        style={{
          flexShrink: 0,
          padding: spacing[1],
          backgroundColor: 'transparent',
          border: 'none',
          color: 'rgba(16, 42, 114, 0.5)',
          cursor: 'pointer',
          borderRadius: borderRadius.md,
          display: 'flex',
          alignItems: 'center',
          justifyContent: 'center',
        }}
      >
        <svg
          width="20"
          height="20"
          viewBox="0 0 24 24"
          fill="none"
          stroke="currentColor"
          strokeWidth="2"
        >
          <line x1="18" y1="6" x2="6" y2="18" />
          <line x1="6" y1="6" x2="18" y2="18" />
        </svg>
      </button>
    </div>
  );
};

// ============================================================
// MODAL / DIALOG
// ============================================================

interface ModalProps {
  open: boolean;
  onClose: () => void;
  title?: string;
  description?: string;
  children: React.ReactNode;
  size?: 'sm' | 'md' | 'lg' | 'xl' | 'full';
  hideCloseButton?: boolean;
  closeOnOverlayClick?: boolean;
  closeOnEscape?: boolean;
  className?: string;
}

const sizeStyles = {
  sm: { maxWidth: '400px' },
  md: { maxWidth: '560px' },
  lg: { maxWidth: '720px' },
  xl: { maxWidth: '960px' },
  full: { maxWidth: '100%', margin: 0, borderRadius: 0 },
};

export const Modal: React.FC<ModalProps> = ({
  open,
  onClose,
  title,
  description,
  children,
  size = 'md',
  hideCloseButton = false,
  closeOnOverlayClick = true,
  closeOnEscape = true,
  className,
}) => {
  if (!open) return null;

  useEffect(() => {
    const handleEscape = (event: KeyboardEvent) => {
      if (event.key === 'Escape' && closeOnEscape) onClose();
    };

    document.addEventListener('keydown', handleEscape);
    document.body.style.overflow = 'hidden';

    return () => {
      document.removeEventListener('keydown', handleEscape);
      document.body.style.overflow = '';
    };
  }, [open, closeOnEscape, onClose]);

  const sizes = sizeStyles[size];

  return createPortal(
    <div
      className={cn('modal-overlay', className)}
      style={{
        position: 'fixed',
        inset: 0,
        zIndex: zIndex.modal,
        display: 'flex',
        alignItems: 'center',
        justifyContent: 'center',
        padding: spacing[4],
        backgroundColor: 'rgba(16, 42, 114, 0.5)',
        animation: `fadeIn ${motion.duration.fast} ${motion.easing.easeOut}`,
      }}
      onClick={closeOnOverlayClick ? onClose : undefined}
      role="dialog"
      aria-modal="true"
      aria-labelledby={title ? 'modal-title' : undefined}
      aria-describedby={description ? 'modal-description' : undefined}
    >
      <div
        className="modal-content"
        style={{
          width: '100%',
          maxWidth: sizes.maxWidth,
          maxHeight: '90vh',
          backgroundColor: colours.white,
          borderRadius: size === 'full' ? 0 : borderRadius['2xl'],
          boxShadow: shadows.xl,
          overflow: 'hidden',
          display: 'flex',
          flexDirection: 'column',
          animation: `slideUp ${motion.duration.normal} ${motion.easing.easeOut}`,
        }}
        onClick={e => e.stopPropagation()}
      >
        {(title || !hideCloseButton) && (
          <div
            style={{
              display: 'flex',
              alignItems: 'flex-start',
              justifyContent: 'space-between',
              padding: spacing[6],
              borderBottom: `1px solid rgba(16, 42, 114, 0.1)`,
            }}
          >
            <div>
              {title && (
                <h2
                  id="modal-title"
                  style={{
                    fontFamily: typography.fontFamily.display.join(', '),
                    fontSize: typography.fontSize['2xl'],
                    fontWeight: 700,
                    color: colours.darkNavy,
                    margin: 0,
                  }}
                >
                  {title}
                </h2>
              )}
              {description && (
                <p
                  id="modal-description"
                  style={{
                    fontSize: typography.fontSize.sm,
                    color: 'rgba(16, 42, 114, 0.6)',
                    margin: `${spacing[1]} 0 0 0`,
                  }}
                >
                  {description}
                </p>
              )}
            </div>
            {!hideCloseButton && (
              <button
                type="button"
                onClick={onClose}
                aria-label="Close modal"
                style={{
                  padding: spacing[2],
                  backgroundColor: 'transparent',
                  border: 'none',
                  color: 'rgba(16, 42, 114, 0.5)',
                  cursor: 'pointer',
                  borderRadius: borderRadius.md,
                  display: 'flex',
                  alignItems: 'center',
                  justifyContent: 'center',
                  transition: `background-color ${motion.duration.fast} ${motion.easing.easeOut}`,
                }}
                onMouseOver={e =>
                  (e.currentTarget.style.backgroundColor = 'rgba(16, 42, 114, 0.1)')
                }
                onMouseOut={e => (e.currentTarget.style.backgroundColor = 'transparent')}
              >
                <svg
                  width="24"
                  height="24"
                  viewBox="0 0 24 24"
                  fill="none"
                  stroke="currentColor"
                  strokeWidth="2"
                >
                  <line x1="18" y1="6" x2="6" y2="18" />
                  <line x1="6" y1="6" x2="18" y2="18" />
                </svg>
              </button>
            )}
          </div>
        )}
        <div style={{ flex: 1, overflow: 'auto', padding: spacing[6] }}>{children}</div>
      </div>
    </div>,
    document.body
  );
};

// ============================================================
// CONFIRMATION DIALOG
// ============================================================

export interface ConfirmDialogProps {
  open: boolean;
  onClose: () => void;
  onConfirm: () => void;
  title: string;
  message: React.ReactNode;
  confirmLabel?: string;
  cancelLabel?: string;
  variant?: 'default' | 'destructive';
  loading?: boolean;
}

export const ConfirmDialog: React.FC<ConfirmDialogProps> = ({
  open,
  onClose,
  onConfirm,
  title,
  message,
  confirmLabel = 'Confirm',
  cancelLabel = 'Cancel',
  variant = 'default',
  loading = false,
}) => (
  <Modal open={open} onClose={onClose} title={title} size="sm">
    <div
      style={{
        color: colours.darkNavy,
        fontSize: typography.fontSize.base,
        lineHeight: 1.6,
        marginBottom: spacing[6],
      }}
    >
      {message}
    </div>
    <div style={{ display: 'flex', justifyContent: 'flex-end', gap: spacing[3] }}>
      <Button variant="ghost" onClick={onClose} disabled={loading}>
        {cancelLabel}
      </Button>
      <Button
        variant={variant === 'destructive' ? 'destructive' : 'primary'}
        onClick={onConfirm}
        loading={loading}
      >
        {confirmLabel}
      </Button>
    </div>
  </Modal>
);

// ============================================================
// TOOLTIP
// ============================================================

export interface TooltipProps {
  content: React.ReactNode;
  children: React.ReactElement;
  position?: 'top' | 'bottom' | 'left' | 'right';
  delay?: number;
  className?: string;
}

export const Tooltip: React.FC<TooltipProps> = ({
  content,
  children,
  position = 'top',
  delay = 200,
  className,
}) => {
  const [visible, setVisible] = useState(false);
  const timeoutRef = React.useRef<ReturnType<typeof setTimeout>>();

  const show = () => {
    timeoutRef.current = setTimeout(() => setVisible(true), delay);
  };

  const hide = () => {
    if (timeoutRef.current) clearTimeout(timeoutRef.current);
    setVisible(false);
  };

  const positions = {
    top: { bottom: '100%', left: '50%', transform: 'translateX(-50%) translateY(-8px)' },
    bottom: { top: '100%', left: '50%', transform: 'translateX(-50%) translateY(8px)' },
    left: { right: '100%', top: '50%', transform: 'translateY(-50%) translateX(-8px)' },
    right: { left: '100%', top: '50%', transform: 'translateY(-50%) translateX(8px)' },
  };

  const arrows = {
    top: {
      bottom: '-4px',
      left: '50%',
      transform: 'translateX(-50%)',
      borderTopColor: colours.darkNavy,
    },
    bottom: {
      top: '-4px',
      left: '50%',
      transform: 'translateX(-50%)',
      borderBottomColor: colours.darkNavy,
    },
    left: {
      right: '-4px',
      top: '50%',
      transform: 'translateY(-50%)',
      borderLeftColor: colours.darkNavy,
    },
    right: {
      left: '-4px',
      top: '50%',
      transform: 'translateY(-50%)',
      borderRightColor: colours.darkNavy,
    },
  };

  return (
    <div
      style={{ position: 'relative', display: 'inline-block' }}
      onMouseEnter={show}
      onMouseLeave={hide}
      onFocus={show}
      onBlur={hide}
    >
      {React.cloneElement(children, { 'aria-describedby': visible ? 'tooltip' : undefined })}
      {visible && (
        <div
          id="tooltip"
          role="tooltip"
          className={cn('tooltip', className)}
          style={{
            position: 'absolute',
            zIndex: zIndex.tooltip,
            padding: `${spacing[2]} ${spacing[3]}`,
            backgroundColor: colours.darkNavy,
            color: colours.white,
            fontSize: typography.fontSize.xs,
            fontWeight: 500,
            borderRadius: borderRadius.md,
            whiteSpace: 'nowrap',
            boxShadow: shadows.lg,
            ...positions[position],
            animation: `fadeIn ${motion.duration.fast} ${motion.easing.easeOut}`,
          }}
        >
          {content}
          <div
            style={{
              position: 'absolute',
              width: 0,
              height: 0,
              borderWidth: 4,
              borderStyle: 'solid',
              borderColor: 'transparent',
              ...arrows[position],
            }}
          />
        </div>
      )}
    </div>
  );
};

// ============================================================
// POPOVER
// ============================================================

export interface PopoverProps {
  trigger: React.ReactElement;
  content: React.ReactNode;
  position?: 'top' | 'bottom' | 'left' | 'right';
  align?: 'start' | 'center' | 'end';
  className?: string;
}

export const Popover: React.FC<PopoverProps> = ({
  trigger,
  content,
  position = 'bottom',
  align = 'start',
  className,
}) => {
  const [open, setOpen] = useState(false);
  const triggerRef = React.useRef<HTMLDivElement>(null);
  const popoverRef = React.useRef<HTMLDivElement>(null);

  useEffect(() => {
    const handleClickOutside = (event: MouseEvent) => {
      if (
        triggerRef.current?.contains(event.target as Node) ||
        popoverRef.current?.contains(event.target as Node)
      )
        return;
      setOpen(false);
    };

    document.addEventListener('mousedown', handleClickOutside);
    return () => document.removeEventListener('mousedown', handleClickOutside);
  }, []);

  const positions = {
    top: {
      bottom: '100%',
      left: align === 'center' ? '50%' : align === 'end' ? 'auto' : 0,
      right: align === 'end' ? 0 : 'auto',
      transform: align === 'center' ? 'translateX(-50%) translateY(-8px)' : undefined,
      marginBottom: spacing[2],
    },
    bottom: {
      top: '100%',
      left: align === 'center' ? '50%' : align === 'end' ? 'auto' : 0,
      right: align === 'end' ? 0 : 'auto',
      transform: align === 'center' ? 'translateX(-50%) translateY(8px)' : undefined,
      marginTop: spacing[2],
    },
    left: {
      right: '100%',
      top: align === 'center' ? '50%' : align === 'end' ? 'auto' : 0,
      bottom: align === 'end' ? 0 : 'auto',
      transform: align === 'center' ? 'translateY(-50%) translateX(-8px)' : undefined,
      marginRight: spacing[2],
    },
    right: {
      left: '100%',
      top: align === 'center' ? '50%' : align === 'end' ? 'auto' : 0,
      bottom: align === 'end' ? 0 : 'auto',
      transform: align === 'center' ? 'translateY(-50%) translateX(8px)' : undefined,
      marginLeft: spacing[2],
    },
  };

  return (
    <div style={{ position: 'relative', display: 'inline-block' }}>
      <div ref={triggerRef} onClick={() => setOpen(!open)} style={{ display: 'inline-block' }}>
        {trigger}
      </div>
      {open &&
        createPortal(
          <div
            ref={popoverRef}
            role="dialog"
            className={cn('popover', className)}
            style={{
              position: 'absolute',
              zIndex: zIndex.popover,
              minWidth: 240,
              maxWidth: 360,
              backgroundColor: colours.white,
              borderRadius: borderRadius.lg,
              boxShadow: shadows.xl,
              border: `1px solid rgba(16, 42, 114, 0.1)`,
              padding: spacing[3],
              ...positions[position],
              animation: `fadeIn ${motion.duration.fast} ${motion.easing.easeOut}`,
            }}
          >
            {content}
          </div>,
          document.body
        )}
    </div>
  );
};

// ============================================================
// SKELETON
// ============================================================

export interface SkeletonProps {
  variant?: 'text' | 'circular' | 'rectangular' | 'card';
  width?: string | number;
  height?: string | number;
  lines?: number;
  className?: string;
  style?: React.CSSProperties;
}

export const Skeleton: React.FC<SkeletonProps> = ({
  variant = 'text',
  width = '100%',
  height,
  lines = 1,
  className,
}) => {
  if (variant === 'card') {
    return (
      <div
        className={cn('skeleton skeleton-card', className)}
        style={{
          backgroundColor: colours.white,
          borderRadius: borderRadius.xl,
          border: `1px solid rgba(16, 42, 114, 0.1)`,
          padding: spacing[6],
        }}
      >
        <Skeleton variant="circular" width={48} height={48} />
        <Skeleton variant="text" width="40%" height={20} style={{ marginTop: spacing[4] }} />
        <Skeleton variant="text" width="60%" height={20} style={{ marginTop: spacing[2] }} />
        <Skeleton variant="text" width="100%" height={20} style={{ marginTop: spacing[2] }} />
        <Skeleton variant="text" width="80%" height={20} style={{ marginTop: spacing[2] }} />
      </div>
    );
  }

  if (variant === 'circular') {
    return (
      <div
        className={cn('skeleton', className)}
        style={{
          width,
          height: height || width,
          borderRadius: '50%',
          backgroundColor: 'rgba(16, 42, 114, 0.1)',
          animation: `pulse ${motion.duration.slow} ${motion.easing.easeInOut} infinite`,
        }}
      />
    );
  }

  if (variant === 'rectangular') {
    return (
      <div
        className={cn('skeleton', className)}
        style={{
          width,
          height: height || 100,
          borderRadius: borderRadius.lg,
          backgroundColor: 'rgba(16, 42, 114, 0.1)',
          animation: `pulse ${motion.duration.slow} ${motion.easing.easeInOut} infinite`,
        }}
      />
    );
  }

  // Text variant
  const lineItems = Array.from({ length: lines }, (_, i) => (
    <div
      key={i}
      style={{
        width: i === lines - 1 && typeof width === 'string' && width.includes('%') ? '60%' : width,
        height: height || 16,
        borderRadius: borderRadius.sm,
        backgroundColor: 'rgba(16, 42, 114, 0.1)',
        marginTop: i > 0 ? spacing[2] : 0,
        animation: `pulse ${motion.duration.slow} ${motion.easing.easeInOut} infinite`,
        animationDelay: `${i * 100}ms`,
      }}
    />
  ));

  return <div className={cn('skeleton skeleton-text', className)}>{lineItems}</div>;
};

// ============================================================
// SPINNER
// ============================================================

export interface SpinnerProps {
  size?: 'sm' | 'md' | 'lg';
  color?: string;
  className?: string;
}

export const Spinner: React.FC<SpinnerProps> = ({
  size = 'md',
  color = colours.deepBlue,
  className,
}) => {
  const sizeMap = { sm: 16, md: 24, lg: 32 };
  const strokeWidth = sizeMap[size] / 8;

  return (
    <svg
      className={cn('spinner', className)}
      width={sizeMap[size]}
      height={sizeMap[size]}
      viewBox="0 0 24 24"
      fill="none"
      style={{ animation: 'spin 1s linear infinite', color }}
      aria-hidden="true"
    >
      <circle
        cx="12"
        cy="12"
        r="10"
        stroke="currentColor"
        strokeWidth={strokeWidth}
        strokeLinecap="round"
        strokeDasharray="31.4 31.4"
      />
    </svg>
  );
};

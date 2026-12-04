/**
 * InnovaSci Open Academy Brand Components
 * Seal, Logo, PoweredBy, Tagline
 */

import React from 'react';
import { cn } from '../../utils';

// Seal SVG (simplified - replace with actual seal SVG)
const SealSVG: React.FC<{
  className?: string;
  width?: number;
  height?: number;
  variant?: 'colour' | 'navy' | 'white';
}> = ({ className, width = 48, height = 48, variant = 'colour' }) => (
  <svg
    width={width}
    height={height}
    viewBox="0 0 120 120"
    fill="none"
    xmlns="http://www.w3.org/2000/svg"
    className={cn('brand-seal', className)}
    role="img"
    aria-label="InnovaSci Open Academy Seal"
  >
    {/* Flask and brain-circuit emblem */}
    <circle
      cx="60"
      cy="60"
      r="55"
      stroke={variant === 'white' ? '#FFFFFF' : variant === 'navy' ? '#102A72' : '#780AFA'}
      strokeWidth="3"
    />
    {/* Simplified flask shape */}
    <path
      d="M60 25 L50 45 L55 45 L55 80 L65 80 L65 45 L70 45 Z"
      fill={variant === 'white' ? '#FFFFFF' : variant === 'navy' ? '#102A72' : '#780AFA'}
    />
    {/* Brain circuit lines */}
    <path
      d="M45 55 Q50 50 55 55 Q60 60 65 55 Q70 50 75 55"
      stroke={variant === 'white' ? '#FFFFFF' : variant === 'navy' ? '#102A72' : '#3A31F8'}
      strokeWidth="2"
      fill="none"
    />
    <path
      d="M45 65 Q50 70 55 65 Q60 60 65 65 Q70 70 75 65"
      stroke={variant === 'white' ? '#FFFFFF' : variant === 'navy' ? '#102A72' : '#3A31F8'}
      strokeWidth="2"
      fill="none"
    />
    {/* Tagline ring text (simplified) */}
    <text
      x="60"
      y="100"
      textAnchor="middle"
      fontSize="6"
      fill={variant === 'white' ? '#FFFFFF' : variant === 'navy' ? '#102A72' : '#780AFA'}
      fontWeight="bold"
    >
      Learn without limits. Lead without fear.
    </text>
  </svg>
);

// Small mark for favicon/app icon
const SmallMarkSVG: React.FC<{ className?: string; width?: number; height?: number }> = ({
  className,
  width = 32,
  height = 32,
}) => (
  <svg
    width={width}
    height={height}
    viewBox="0 0 60 60"
    fill="none"
    xmlns="http://www.w3.org/2000/svg"
    className={cn('brand-small-mark', className)}
    role="img"
    aria-label="InnovaSci Open Academy"
  >
    <circle cx="30" cy="30" r="28" stroke="#780AFA" strokeWidth="2" />
    <path d="M30 12 L25 22 L28 22 L28 40 L32 40 L32 22 L35 22 Z" fill="#780AFA" />
    <path d="M22 35 Q27 30 30 35 Q33 30 38 35" stroke="#3A31F8" strokeWidth="1.5" fill="none" />
    <path d="M22 25 Q27 30 30 25 Q33 30 38 25" stroke="#3A31F8" strokeWidth="1.5" fill="none" />
  </svg>
);

/**
 * Academy Seal Component
 * The seal is the Academy's logo, used on screen and on every document
 */
export interface SealProps {
  size?: 'sm' | 'md' | 'lg' | 'xl';
  variant?: 'colour' | 'navy' | 'white';
  className?: string;
}

export const Seal: React.FC<SealProps> = ({ size = 'md', variant = 'colour', className }) => {
  const sizeMap = {
    sm: 32,
    md: 48,
    lg: 80,
    xl: 120,
  };

  const dimension = sizeMap[size];

  return <SealSVG width={dimension} height={dimension} variant={variant} className={className} />;
};

/**
 * Small Mark Component
 * For favicon, app icon, mobile header
 */
export interface SmallMarkProps {
  size?: number;
  className?: string;
}

export const SmallMark: React.FC<SmallMarkProps> = ({ size = 32, className }) => (
  <SmallMarkSVG width={size} height={size} className={className} />
);

/**
 * Horizontal Lockup Component
 * Seal beside "InnovaSci Open Academy" with tagline in purple capitals
 */
export interface HorizontalLockupProps {
  variant?: 'colour' | 'navy' | 'white';
  showTagline?: boolean;
  className?: string;
}

export const HorizontalLockup: React.FC<HorizontalLockupProps> = ({
  variant = 'colour',
  showTagline = true,
  className,
}) => {
  const textColor = variant === 'white' ? '#FFFFFF' : '#102A72';
  const taglineColor = variant === 'white' ? '#FFFFFF' : '#780AFA';

  return (
    <div className={cn('flex items-center gap-4', className)} style={{ color: textColor }}>
      <Seal size="md" variant={variant} />
      <div>
        <span
          style={{
            fontFamily: 'Inter Display, Inter, system-ui, sans-serif',
            fontWeight: 700,
            fontSize: '1.5rem',
          }}
        >
          InnovaSci Open Academy
        </span>
        {showTagline && (
          <div
            style={{
              fontFamily: 'Inter Display, Inter, system-ui, sans-serif',
              fontWeight: 700,
              fontSize: '0.75rem',
              color: taglineColor,
              textTransform: 'uppercase',
              letterSpacing: '0.1em',
              marginTop: '0.25rem',
            }}
          >
            Learn without limits. Lead without fear.
          </div>
        )}
      </div>
    </div>
  );
};

/**
 * Powered By Component
 * Parent emblem appears only in "Powered by InnovaSci"
 */
export interface PoweredByProps {
  variant?: 'colour' | 'navy' | 'white';
  className?: string;
}

export const PoweredBy: React.FC<PoweredByProps> = ({ variant = 'colour', className }) => {
  const textColor = variant === 'white' ? '#FFFFFF' : '#102A72';
  const emblemColor = variant === 'white' ? '#FFFFFF' : '#780AFA';

  return (
    <div className={cn('flex items-center gap-2 text-sm', className)} style={{ color: textColor }}>
      <span style={{ fontFamily: 'Inter, system-ui, sans-serif' }}>Powered by</span>
      {/* InnovaSci parent emblem - simplified */}
      <svg
        width="20"
        height="20"
        viewBox="0 0 20 20"
        fill="none"
        xmlns="http://www.w3.org/2000/svg"
        aria-hidden="true"
      >
        <circle cx="10" cy="10" r="9" stroke={emblemColor} strokeWidth="1.5" />
        <path d="M10 5 L8 10 L12 10 Z" fill={emblemColor} />
        <path d="M10 15 L8 10 L12 10 Z" fill={emblemColor} />
        <path d="M5 10 L10 8 L10 12 Z" fill={emblemColor} />
        <path d="M15 10 L10 8 L10 12 Z" fill={emblemColor} />
      </svg>
      <span style={{ fontFamily: 'Inter, system-ui, sans-serif', fontWeight: 500 }}>InnovaSci</span>
    </div>
  );
};

/**
 * Tagline Component
 * Full tagline, never shortened
 */
export interface TaglineProps {
  variant?: 'colour' | 'navy' | 'white';
  size?: 'sm' | 'md' | 'lg';
  className?: string;
}

export const Tagline: React.FC<TaglineProps> = ({ variant = 'colour', size = 'md', className }) => {
  const colorMap = {
    colour: '#780AFA',
    navy: '#102A72',
    white: '#FFFFFF',
  };

  const sizeMap = {
    sm: '0.875rem',
    md: '1.125rem',
    lg: '1.5rem',
  };

  return (
    <p
      className={cn('brand-tagline', className)}
      style={{
        fontFamily: 'Inter Display, Inter, system-ui, sans-serif',
        fontWeight: 700,
        fontSize: sizeMap[size],
        color: colorMap[variant],
        textTransform: 'uppercase',
        letterSpacing: '0.05em',
      }}
    >
      Learn without limits. Lead without fear.
    </p>
  );
};

// Design Tokens matching Product/docs/ui-ux-spec.md

export const COLORS = {
  primary: '#4F46E5',
  primaryHover: '#4338CA',
  bgCanvas: '#F8FAFC',
  bgSurface: '#FFFFFF',
  borderSubtle: '#E2E8F0',
  textMain: '#0F172A',
  textMuted: '#64748B',
} as const;

export const STATUS_BADGES = {
  neutral: { bg: '#F1F5F9', text: '#475569' },
  info: { bg: '#DBEAFE', text: '#1D4ED8' },
  warning: { bg: '#FEF3C7', text: '#B45309' },
  success: { bg: '#DCFCE7', text: '#15803D' },
  danger: { bg: '#FEE2E2', text: '#B91C1C' },
} as const;

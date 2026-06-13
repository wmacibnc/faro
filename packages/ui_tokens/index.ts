export const colors = {
  primary: '#0F172A',
  secondary: '#14B8A6',
  accent: '#F97316',
  background: '#F8FAFC',
  success: '#22C55E',
  danger: '#EF4444',
  text: '#1E293B',
  white: '#FFFFFF',
  gray: {
    50: '#F8FAFC',
    100: '#F1F5F9',
    200: '#E2E8F0',
    300: '#CBD5E1',
    400: '#94A3B8',
    500: '#64748B',
    600: '#475569',
    700: '#334155',
    800: '#1E293B',
    900: '#0F172A',
  }
};

export const typography = {
  fontFamily: 'Inter',
  title: {
    fontSize: 24,
    fontWeight: 'bold' as const,
  },
  body: {
    fontSize: 16,
    fontWeight: 'regular' as const,
  },
  button: {
    fontSize: 16,
    fontWeight: '600' as const,
    textTransform: 'none' as const,
  },
  caption: {
    fontSize: 14,
    fontWeight: 'regular' as const,
  }
};

export const spacing = {
  xs: 4,
  sm: 8,
  md: 16,
  lg: 24,
  xl: 32,
  xxl: 48,
};

export const minTouchTarget = 56;
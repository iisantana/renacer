/**
 * Identidad Renacer: un sol que nace sobre una mancuerna.
 * Azul noche de fondo, naranja y ámbar del amanecer como acento.
 */
export const palette = {
  noche950: '#0B0F1A',
  noche900: '#0D1220',
  noche800: '#161D2C',
  noche700: '#1F2738',
  noche600: '#2A3346',
  naranja: '#FF8A3D',
  ambar: '#FFB648',
  sol: '#FFD45C',
  brasa: '#F0662A',
  agua: '#4FA3E3',
  hoja: '#5BBF7A',
} as const;

type ColorToken =
  | 'background'
  | 'surface'
  | 'surfaceRaised'
  | 'border'
  | 'fieldBorder'
  | 'text'
  | 'textMuted'
  | 'accent'
  | 'accentEnd'
  | 'onAccent'
  | 'link'
  | 'danger'
  | 'steel'
  | 'glow';
export type Colors = Record<ColorToken, string>;

const dark: Colors = {
  background: palette.noche900,
  surface: palette.noche800,
  surfaceRaised: palette.noche700,
  border: palette.noche600,
  fieldBorder: '#68758E',
  text: '#F5F1EB',
  textMuted: '#A6AFC0',
  accent: palette.naranja,
  accentEnd: palette.ambar,
  onAccent: '#1A0E05',
  link: '#FFA45C',
  danger: '#FF8E80',
  steel: '#C9CED6',
  glow: palette.brasa,
};

const light: Colors = {
  background: '#F8F5F0',
  surface: '#FFFFFF',
  surfaceRaised: '#F0EBE3',
  border: '#E3DBCF',
  fieldBorder: '#8C8478',
  text: '#1B1F2A',
  textMuted: '#585F6E',
  accent: palette.naranja,
  accentEnd: palette.ambar,
  onAccent: '#1A0E05',
  link: '#A84B0E',
  danger: '#B3261E',
  steel: '#8A93A0',
  glow: palette.ambar,
};

export const themes = { dark, light };
export type ThemeName = keyof typeof themes;

export const space = { xs: 4, sm: 8, md: 16, lg: 24, xl: 32, xxl: 48 } as const;
export const radius = { control: 14, card: 20, pill: 999 } as const;

/** 48 dp es el mínimo táctil de Android; 56 para tocar entre series con las manos cansadas. */
export const touch = { min: 48, primary: 56 } as const;

export const fonts = {
  display: 'Montserrat_700Bold',
  numeric: 'Montserrat_600SemiBold',
  body: 'Figtree_400Regular',
  strong: 'Figtree_600SemiBold',
} as const;

export const type = {
  hero: { fontFamily: fonts.display, fontSize: 38, lineHeight: 44 },
  title: { fontFamily: fonts.display, fontSize: 28, lineHeight: 34 },
  heading: { fontFamily: fonts.display, fontSize: 19, lineHeight: 25 },
  body: { fontFamily: fonts.body, fontSize: 16, lineHeight: 24 },
  strong: { fontFamily: fonts.strong, fontSize: 16, lineHeight: 24 },
  small: { fontFamily: fonts.body, fontSize: 14, lineHeight: 20 },
  overline: { fontFamily: fonts.numeric, fontSize: 12, lineHeight: 16, letterSpacing: 1.6 },
} as const;

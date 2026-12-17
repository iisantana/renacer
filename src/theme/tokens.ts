/**
 * Identidad Renacer.
 * Los colores de los discos siguen el código de los discos de competencia: cada color es un peso.
 */
export const palette = {
  petroleo900: '#0B1C1F',
  petroleo800: '#12282C',
  petroleo700: '#1A353A',
  petroleo600: '#2B4D53',
  azufre: '#FFC933',
  disco25: '#E5483A',
  disco20: '#3D7BD9',
  disco15: '#FFC933',
  disco10: '#3FA66B',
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
  | 'onAccent'
  | 'link'
  | 'danger'
  | 'steel';
export type Colors = Record<ColorToken, string>;

const dark: Colors = {
  background: palette.petroleo900,
  surface: palette.petroleo800,
  surfaceRaised: palette.petroleo700,
  border: palette.petroleo600,
  fieldBorder: '#6C8A8D',
  text: '#F1F5F2',
  textMuted: '#A3B9BA',
  accent: palette.azufre,
  onAccent: palette.petroleo900,
  link: palette.azufre,
  danger: '#FF8E80',
  steel: '#7F9A9D',
};

const light: Colors = {
  background: '#F3F6F3',
  surface: '#FFFFFF',
  surfaceRaised: '#E6ECE8',
  border: '#C8D3CE',
  fieldBorder: '#6F8587',
  text: '#0F2A2E',
  textMuted: '#4A6467',
  accent: palette.azufre,
  onAccent: palette.petroleo900,
  link: '#775400',
  danger: '#B3261E',
  steel: '#6F8A8D',
};

export const themes = { dark, light };
export type ThemeName = keyof typeof themes;

export const space = { xs: 4, sm: 8, md: 16, lg: 24, xl: 32, xxl: 48 } as const;
export const radius = { control: 10, card: 16 } as const;

/** 48 dp es el mínimo táctil de Android; 56 para tocar entre series con las manos cansadas. */
export const touch = { min: 48, primary: 56 } as const;

export const fonts = {
  display: 'SairaCondensed_700Bold',
  numeric: 'SairaCondensed_600SemiBold',
  body: 'Figtree_400Regular',
  strong: 'Figtree_600SemiBold',
} as const;

export const type = {
  hero: { fontFamily: fonts.display, fontSize: 46, lineHeight: 48 },
  title: { fontFamily: fonts.display, fontSize: 32, lineHeight: 36 },
  heading: { fontFamily: fonts.display, fontSize: 22, lineHeight: 27 },
  body: { fontFamily: fonts.body, fontSize: 16, lineHeight: 24 },
  strong: { fontFamily: fonts.strong, fontSize: 16, lineHeight: 24 },
  small: { fontFamily: fonts.body, fontSize: 14, lineHeight: 20 },
} as const;

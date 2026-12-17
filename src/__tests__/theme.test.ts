import { themes, type Colors } from '@/theme/tokens';

function luminance(hex: string) {
  const [r, g, b] = [1, 3, 5].map((i) => {
    const c = parseInt(hex.slice(i, i + 2), 16) / 255;
    return c <= 0.04045 ? c / 12.92 : ((c + 0.055) / 1.055) ** 2.4;
  }) as [number, number, number];
  return 0.2126 * r + 0.7152 * g + 0.0722 * b;
}
function contrast(a: string, b: string) {
  const [hi, lo] = [luminance(a), luminance(b)].sort((x, y) => y - x) as [number, number];
  return (hi + 0.05) / (lo + 0.05);
}

const textPairs: [keyof Colors, keyof Colors][] = [
  ['text', 'background'],
  ['text', 'surface'],
  ['text', 'surfaceRaised'],
  ['textMuted', 'background'],
  ['textMuted', 'surface'],
  ['link', 'background'],
  ['link', 'surface'],
  ['danger', 'background'],
  ['danger', 'surface'],
  ['onAccent', 'accent'],
];

describe.each(Object.entries(themes))('contraste WCAG AA, tema %s', (_name, colors) => {
  test.each(textPairs)('%s sobre %s ≥ 4.5', (fg, bg) => {
    expect(contrast(colors[fg], colors[bg])).toBeGreaterThanOrEqual(4.5);
  });
  test('borde de campos ≥ 3', () => {
    expect(contrast(colors.fieldBorder, colors.surface)).toBeGreaterThanOrEqual(3);
    expect(contrast(colors.fieldBorder, colors.background)).toBeGreaterThanOrEqual(3);
  });
});

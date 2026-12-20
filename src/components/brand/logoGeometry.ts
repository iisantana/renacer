/**
 * Geometría del logo, compartida por el componente de la app y el script que genera los iconos.
 * Lienzo 200 × 150: sol semicircular con 11 rayos y una mancuerna delante.
 */
export const LOGO_VIEWBOX = { width: 200, height: 150 } as const;
const CX = 100;
const CY = 100;

export const sun = { cx: CX, cy: CY, r: 44 };
export const sunPath = `M${CX - sun.r},${CY} A${sun.r},${sun.r} 0 0 1 ${CX + sun.r},${CY} Z`;

/** Rayos afilados: el central es el más largo. */
export const rays = Array.from({ length: 11 }, (_, i) => {
  const angle = ((15 + i * 15) * Math.PI) / 180;
  const inner = 53;
  const outer = i === 5 ? 86 : i % 2 === 0 ? 74 : 79;
  const half = 0.1;
  const point = (r: number, a: number) =>
    `${(CX + r * Math.cos(a)).toFixed(1)},${(CY - r * Math.sin(a)).toFixed(1)}`;
  return `M${point(inner, angle - half)} L${point(outer, angle)} L${point(inner, angle + half)} Z`;
});

export const bar = { x: 22, y: 98, width: 156, height: 10, rx: 4 };
export const caps = [
  { x: 14, y: 96, width: 10, height: 14, rx: 3 },
  { x: 176, y: 96, width: 10, height: 14, rx: 3 },
];
export const plates = [
  { x: 40, y: 74, width: 20, height: 58, rx: 7 },
  { x: 140, y: 74, width: 20, height: 58, rx: 7 },
  { x: 24, y: 83, width: 15, height: 40, rx: 6 },
  { x: 161, y: 83, width: 15, height: 40, rx: 6 },
];

export const logoColors = {
  sunTop: '#FFD45C',
  sunBottom: '#FF7A2F',
  plateTop: '#FFB04A',
  plateBottom: '#E9581F',
  barTop: '#F7F7F7',
  barBottom: '#9AA3AD',
  glow: '#FF7A2F',
} as const;

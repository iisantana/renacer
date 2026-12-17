import Svg, { Rect } from 'react-native-svg';

import { useTheme } from '@/theme/ThemeProvider';
import { palette } from '@/theme/tokens';

/**
 * Elemento distintivo de Renacer: una barra que se carga con un disco por lado por cada logro.
 * En la Etapa 2 mostrará los entrenamientos de la semana; los vacíos quedan como contorno.
 */
const plates = [
  { color: palette.disco25, height: 120, width: 20 },
  { color: palette.disco20, height: 120, width: 18 },
  { color: palette.disco15, height: 102, width: 16 },
  { color: palette.disco10, height: 84, width: 14 },
] as const;

const WIDTH = 320;
const HEIGHT = 128;
const MID = HEIGHT / 2;
const SLEEVE = 62; // distancia del centro al tope del disco

type Props = { loaded: number; total?: number; label: string };

export function LoadedBar({ loaded, total = plates.length, label }: Props) {
  const { colors } = useTheme();
  const visible = plates.slice(0, total);
  return (
    <Svg
      width="100%"
      height={HEIGHT}
      viewBox={`0 0 ${WIDTH} ${HEIGHT}`}
      accessible
      accessibilityRole="image"
      accessibilityLabel={label}
    >
      <Rect x={4} y={MID - 4} width={WIDTH - 8} height={8} rx={4} fill={colors.steel} />
      {[-1, 1].map((side) => (
        <Rect
          key={side}
          x={WIDTH / 2 + side * (SLEEVE - 4) - 4}
          y={MID - 14}
          width={8}
          height={28}
          rx={2}
          fill={colors.steel}
        />
      ))}
      {visible.flatMap((plate, index) => {
        const before = visible.slice(0, index).reduce((sum, p) => sum + p.width + 3, 0);
        const start = SLEEVE + 4 + before;
        const isLoaded = index < loaded;
        return [-1, 1].map((side) => (
          <Rect
            key={`${index}-${side}`}
            x={side === 1 ? WIDTH / 2 + start : WIDTH / 2 - start - plate.width}
            y={MID - plate.height / 2}
            width={plate.width}
            height={plate.height}
            rx={4}
            fill={isLoaded ? plate.color : colors.background}
            stroke={isLoaded ? plate.color : colors.steel}
            strokeWidth={1.5}
          />
        ));
      })}
    </Svg>
  );
}

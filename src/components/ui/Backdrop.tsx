import { StyleSheet } from 'react-native';
import Svg, { Defs, RadialGradient, Rect, Stop } from 'react-native-svg';

import { useTheme } from '@/theme/ThemeProvider';

/** Resplandor cálido del amanecer detrás del contenido. Es decorativo y no recibe toques. */
export function Backdrop() {
  const { colors, name } = useTheme();
  const strength = name === 'dark' ? 0.2 : 0.14;
  return (
    <Svg
      width="100%"
      height="100%"
      style={StyleSheet.absoluteFill}
      pointerEvents="none"
      accessible={false}
    >
      <Defs>
        <RadialGradient id="top" cx="10%" cy="0%" r="65%">
          <Stop offset="0" stopColor={colors.glow} stopOpacity={strength} />
          <Stop offset="1" stopColor={colors.glow} stopOpacity={0} />
        </RadialGradient>
        <RadialGradient id="bottom" cx="100%" cy="100%" r="70%">
          <Stop offset="0" stopColor={colors.glow} stopOpacity={strength} />
          <Stop offset="1" stopColor={colors.glow} stopOpacity={0} />
        </RadialGradient>
      </Defs>
      <Rect width="100%" height="100%" fill="url(#top)" />
      <Rect width="100%" height="100%" fill="url(#bottom)" />
    </Svg>
  );
}

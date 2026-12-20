import Svg, {
  Circle,
  Defs,
  LinearGradient,
  Path,
  RadialGradient,
  Rect,
  Stop,
} from 'react-native-svg';

import {
  bar,
  caps,
  LOGO_VIEWBOX,
  logoColors as c,
  plates,
  rays,
  sun,
  sunPath,
} from './logoGeometry';

const glowCenter = sun.cy - 18;

type Props = { width?: number; glow?: boolean };

/** Logo de Renacer dibujado en vector: se ve nítido en cualquier tamaño. */
export function Logo({ width = 160, glow = true }: Props) {
  const height = (width * LOGO_VIEWBOX.height) / LOGO_VIEWBOX.width;
  return (
    <Svg
      width={width}
      height={height}
      viewBox={`0 0 ${LOGO_VIEWBOX.width} ${LOGO_VIEWBOX.height}`}
      accessible
      accessibilityRole="image"
      accessibilityLabel="Logo de Renacer"
    >
      <Defs>
        <RadialGradient id="glow" cx={sun.cx} cy={glowCenter} r={82} gradientUnits="userSpaceOnUse">
          <Stop offset="0" stopColor={c.glow} stopOpacity={0.45} />
          <Stop offset="1" stopColor={c.glow} stopOpacity={0} />
        </RadialGradient>
        <LinearGradient id="sun" x1="0" y1="0" x2="0" y2="1">
          <Stop offset="0" stopColor={c.sunTop} />
          <Stop offset="1" stopColor={c.sunBottom} />
        </LinearGradient>
        <LinearGradient id="plate" x1="0" y1="0" x2="0" y2="1">
          <Stop offset="0" stopColor={c.plateTop} />
          <Stop offset="1" stopColor={c.plateBottom} />
        </LinearGradient>
        <LinearGradient id="bar" x1="0" y1="0" x2="0" y2="1">
          <Stop offset="0" stopColor={c.barTop} />
          <Stop offset="1" stopColor={c.barBottom} />
        </LinearGradient>
      </Defs>
      {glow && <Circle cx={sun.cx} cy={glowCenter} r={82} fill="url(#glow)" />}
      {rays.map((d) => (
        <Path key={d} d={d} fill="url(#sun)" />
      ))}
      <Path d={sunPath} fill="url(#sun)" />
      <Rect {...bar} fill="url(#bar)" />
      {caps.map((cap) => (
        <Rect key={cap.x} {...cap} fill="url(#bar)" />
      ))}
      {plates.map((plate) => (
        <Rect key={plate.x} {...plate} fill="url(#plate)" />
      ))}
    </Svg>
  );
}

import type { ReactNode } from 'react';
import { StyleSheet, View, type ViewStyle } from 'react-native';

import { useTheme } from '@/theme/ThemeProvider';
import { radius, space } from '@/theme/tokens';

/** Tarjeta translúcida, con un borde fino que la separa del fondo. */
export function Card({ children, style }: { children: ReactNode; style?: ViewStyle }) {
  const { colors, name } = useTheme();
  return (
    <View
      style={[
        styles.card,
        {
          backgroundColor: name === 'dark' ? 'rgba(31, 39, 56, 0.72)' : colors.surface,
          borderColor: name === 'dark' ? 'rgba(255, 255, 255, 0.08)' : colors.border,
        },
        style,
      ]}
    >
      {children}
    </View>
  );
}

const styles = StyleSheet.create({
  card: { borderWidth: 1, borderRadius: radius.card, padding: space.lg, gap: space.sm },
});

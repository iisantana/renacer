import { StyleSheet, View } from 'react-native';

import { Text } from '@/components/ui/Text';
import { fonts, space } from '@/theme/tokens';

import { Logo } from './Logo';

/** Logo, nombre y lema, como en la portada de la marca. */
export function Wordmark({ size = 'large' }: { size?: 'large' | 'small' }) {
  const large = size === 'large';
  return (
    <View style={[styles.column, !large && styles.row]}>
      <Logo width={large ? 150 : 56} glow={large} />
      <View style={large && styles.center}>
        <Text style={[styles.name, large ? styles.nameLarge : styles.nameSmall]}>RENACER</Text>
        {large && (
          <Text variant="overline" color="textMuted" style={styles.tagline}>
            COACHING • ENTRENAMIENTO • HÁBITOS
          </Text>
        )}
      </View>
    </View>
  );
}

const styles = StyleSheet.create({
  column: { alignItems: 'center', gap: space.sm },
  row: { flexDirection: 'row', alignSelf: 'flex-start' },
  center: { alignItems: 'center' },
  name: { fontFamily: fonts.display, letterSpacing: 4 },
  nameLarge: { fontSize: 42, lineHeight: 50 },
  nameSmall: { fontSize: 18, lineHeight: 22, letterSpacing: 3 },
  tagline: { textAlign: 'center' },
});

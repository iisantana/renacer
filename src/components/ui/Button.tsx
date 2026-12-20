import { LinearGradient } from 'expo-linear-gradient';
import { ActivityIndicator, Pressable, StyleSheet } from 'react-native';

import { useTheme } from '@/theme/ThemeProvider';
import { radius, space, touch } from '@/theme/tokens';

import { Text } from './Text';

type Props = {
  label: string;
  onPress: () => void;
  variant?: 'primary' | 'secondary' | 'text';
  loading?: boolean;
};

export function Button({ label, onPress, variant = 'primary', loading = false }: Props) {
  const { colors } = useTheme();
  const foreground =
    variant === 'primary' ? 'onAccent' : variant === 'text' ? ('link' as const) : 'text';
  return (
    <Pressable
      accessibilityRole="button"
      accessibilityLabel={label}
      accessibilityState={{ disabled: loading, busy: loading }}
      disabled={loading}
      onPress={onPress}
      style={({ pressed }) => [
        styles.base,
        variant === 'secondary' && { borderWidth: 1.5, borderColor: colors.fieldBorder },
        variant === 'text' && styles.textOnly,
        pressed && styles.pressed,
      ]}
    >
      {variant === 'primary' && (
        <LinearGradient
          colors={[colors.accent, colors.accentEnd]}
          start={{ x: 0, y: 0.5 }}
          end={{ x: 1, y: 0.5 }}
          style={StyleSheet.absoluteFill}
        />
      )}
      {loading ? (
        <ActivityIndicator color={colors[foreground]} />
      ) : (
        <Text variant="strong" color={foreground}>
          {label}
        </Text>
      )}
    </Pressable>
  );
}

const styles = StyleSheet.create({
  base: {
    minHeight: touch.primary,
    borderRadius: radius.control,
    paddingHorizontal: space.lg,
    alignItems: 'center',
    justifyContent: 'center',
    overflow: 'hidden',
  },
  textOnly: { minHeight: touch.min, paddingHorizontal: space.sm },
  pressed: { opacity: 0.75 },
});

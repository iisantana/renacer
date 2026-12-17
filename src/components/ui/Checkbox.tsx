import { Check } from 'lucide-react-native';
import { Pressable, StyleSheet, View } from 'react-native';

import { useTheme } from '@/theme/ThemeProvider';
import { space, touch } from '@/theme/tokens';

import { Text } from './Text';

type Props = {
  label: string;
  checked: boolean;
  onChange: (value: boolean) => void;
  error?: string;
};

export function Checkbox({ label, checked, onChange, error }: Props) {
  const { colors } = useTheme();
  return (
    <View>
      <Pressable
        accessibilityRole="checkbox"
        accessibilityLabel={label}
        accessibilityState={{ checked }}
        aria-checked={checked}
        onPress={() => onChange(!checked)}
        style={styles.row}
      >
        <View
          style={[
            styles.box,
            { borderColor: error ? colors.danger : colors.fieldBorder },
            checked && { backgroundColor: colors.accent, borderColor: colors.accent },
          ]}
        >
          {checked && <Check size={18} strokeWidth={3} color={colors.onAccent} />}
        </View>
        <Text variant="small" style={styles.label}>
          {label}
        </Text>
      </Pressable>
      {error && (
        <Text variant="small" color="danger" accessibilityLiveRegion="polite">
          {error}
        </Text>
      )}
    </View>
  );
}

const styles = StyleSheet.create({
  row: { flexDirection: 'row', gap: space.md, alignItems: 'flex-start', minHeight: touch.min },
  box: {
    width: 26,
    height: 26,
    borderRadius: 6,
    borderWidth: 1.5,
    alignItems: 'center',
    justifyContent: 'center',
  },
  label: { flex: 1, paddingTop: 3 },
});

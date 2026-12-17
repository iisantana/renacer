import { useState } from 'react';
import { Pressable, StyleSheet, TextInput, View, type TextInputProps } from 'react-native';

import { useTheme } from '@/theme/ThemeProvider';
import { radius, space, touch, type as typography } from '@/theme/tokens';

import { Text } from './Text';

type Props = Omit<TextInputProps, 'style'> & {
  label: string;
  hint?: string;
  error?: string;
  password?: boolean;
};

export function TextField({ label, hint, error, password = false, ...rest }: Props) {
  const { colors } = useTheme();
  const [focused, setFocused] = useState(false);
  const [visible, setVisible] = useState(false);
  return (
    <View style={styles.group}>
      <Text variant="strong">{label}</Text>
      <View
        style={[
          styles.field,
          {
            backgroundColor: colors.surface,
            borderColor: error ? colors.danger : focused ? colors.link : colors.fieldBorder,
          },
        ]}
      >
        <TextInput
          accessibilityLabel={label}
          accessibilityHint={error ?? hint}
          placeholderTextColor={colors.textMuted}
          secureTextEntry={password && !visible}
          onFocus={() => setFocused(true)}
          onBlur={() => setFocused(false)}
          style={[typography.body, styles.input, { color: colors.text }]}
          {...rest}
        />
        {password && (
          <Pressable
            accessibilityRole="button"
            accessibilityLabel={visible ? 'Ocultar contraseña' : 'Mostrar contraseña'}
            onPress={() => setVisible((value) => !value)}
            style={styles.toggle}
          >
            <Text variant="small" color="link">
              {visible ? 'Ocultar' : 'Mostrar'}
            </Text>
          </Pressable>
        )}
      </View>
      {(error ?? hint) && (
        <Text
          variant="small"
          color={error ? 'danger' : 'textMuted'}
          accessibilityLiveRegion={error ? 'polite' : 'none'}
        >
          {error ?? hint}
        </Text>
      )}
    </View>
  );
}

const styles = StyleSheet.create({
  group: { gap: space.xs + 2 },
  field: {
    flexDirection: 'row',
    borderWidth: 1.5,
    borderRadius: radius.control,
    minHeight: touch.primary,
  },
  input: { flex: 1, minWidth: 0, paddingHorizontal: space.md, outlineWidth: 0 },
  toggle: { minWidth: touch.min, justifyContent: 'center', paddingHorizontal: space.md },
});

import { Text as RNText, type TextProps } from 'react-native';

import { useTheme } from '@/theme/ThemeProvider';
import { type as typography, type Colors } from '@/theme/tokens';

type Props = TextProps & { variant?: keyof typeof typography; color?: keyof Colors };

export function Text({ variant = 'body', color = 'text', style, ...rest }: Props) {
  const { colors } = useTheme();
  const isHeading = variant === 'hero' || variant === 'title' || variant === 'heading';
  return (
    <RNText
      accessibilityRole={isHeading ? 'header' : undefined}
      style={[typography[variant], { color: colors[color] }, style]}
      {...rest}
    />
  );
}

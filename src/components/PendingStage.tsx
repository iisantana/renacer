import { StyleSheet, View } from 'react-native';

import { useTheme } from '@/theme/ThemeProvider';
import { radius, space } from '@/theme/tokens';

import { Screen } from './ui/Screen';
import { Text } from './ui/Text';

/** Reserva la ruta sin simular funciones: no lleva botones ni datos de ejemplo. */
export function PendingStage({
  title,
  stage,
  scope,
}: {
  title: string;
  stage: number;
  scope: string;
}) {
  const { colors } = useTheme();
  return (
    <Screen inTabs>
      <Text variant="title">{title}</Text>
      <View style={[styles.card, { borderColor: colors.border, backgroundColor: colors.surface }]}>
        <Text variant="heading">Se construye en la Etapa {stage}</Text>
        <Text color="textMuted">{scope}</Text>
      </View>
    </Screen>
  );
}

const styles = StyleSheet.create({
  card: { borderWidth: 1, borderRadius: radius.card, padding: space.lg, gap: space.sm },
});

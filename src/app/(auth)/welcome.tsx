import { useRouter } from 'expo-router';
import { StyleSheet, View } from 'react-native';

import { Wordmark } from '@/components/brand/Wordmark';
import { Button } from '@/components/ui/Button';
import { Screen } from '@/components/ui/Screen';
import { Text } from '@/components/ui/Text';
import { space } from '@/theme/tokens';

export default function Welcome() {
  const router = useRouter();
  return (
    <Screen>
      <View style={styles.center}>
        <Wordmark />
        <View style={styles.copy}>
          <Text variant="heading" style={styles.centered}>
            Un nuevo comienzo, desde adentro.
          </Text>
          <Text color="textMuted" style={styles.centered}>
            Entrena con tu coach, anota cada serie y mira cómo progresas semana a semana.
          </Text>
        </View>
      </View>
      <View style={styles.actions}>
        <Button label="Crear cuenta gratis" onPress={() => router.push('/register')} />
        <Button label="Ya tengo cuenta" variant="secondary" onPress={() => router.push('/login')} />
      </View>
    </Screen>
  );
}

const styles = StyleSheet.create({
  center: { flex: 1, justifyContent: 'center', gap: space.xl },
  copy: { gap: space.sm },
  centered: { textAlign: 'center' },
  actions: { gap: space.md },
});

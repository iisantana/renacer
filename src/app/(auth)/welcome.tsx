import { useRouter } from 'expo-router';
import { StyleSheet, View } from 'react-native';

import { LoadedBar } from '@/components/LoadedBar';
import { Button } from '@/components/ui/Button';
import { Screen } from '@/components/ui/Screen';
import { Text } from '@/components/ui/Text';
import { space } from '@/theme/tokens';

export default function Welcome() {
  const router = useRouter();
  return (
    <Screen>
      <Text variant="heading" color="link">
        Renacer
      </Text>
      <View style={styles.center}>
        <LoadedBar loaded={4} label="Barra cargada con discos de colores" />
        <Text variant="hero">Cada serie suma.</Text>
        <Text color="textMuted">
          Crea tus rutinas, anota cada peso y mira cómo progresas semana a semana.
        </Text>
      </View>
      <View style={styles.actions}>
        <Button label="Crear cuenta gratis" onPress={() => router.push('/register')} />
        <Button label="Ya tengo cuenta" variant="secondary" onPress={() => router.push('/login')} />
      </View>
    </Screen>
  );
}

const styles = StyleSheet.create({
  center: { flex: 1, justifyContent: 'center', gap: space.lg },
  actions: { gap: space.md },
});

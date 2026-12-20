import { View } from 'react-native';

import { StageCard } from '@/components/PendingStage';
import { Screen } from '@/components/ui/Screen';
import { Text } from '@/components/ui/Text';
import { useSession } from '@/features/auth/SessionProvider';

export default function Home() {
  const { account } = useSession();
  const firstName = account?.fullName.trim().split(/\s+/)[0];
  return (
    <Screen inTabs>
      <View>
        <Text variant="title">{firstName ? `Hola, ${firstName}` : 'Hola'}</Text>
        <Text color="textMuted">Tu nuevo inicio es hoy.</Text>
      </View>
      <StageCard
        stage={2}
        scope="Entrenamiento de hoy, sesión interrumpida, racha semanal y accesos directos."
      />
    </Screen>
  );
}

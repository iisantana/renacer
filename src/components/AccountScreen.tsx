import { useState } from 'react';
import { View } from 'react-native';

import { authErrorMessage } from '@/features/auth/authErrors';
import { useSession } from '@/features/auth/SessionProvider';
import { requireSupabase } from '@/lib/supabase';
import { useTheme, type ThemePreference } from '@/theme/ThemeProvider';
import { space } from '@/theme/tokens';

import { Button } from './ui/Button';
import { Screen } from './ui/Screen';
import { Segmented } from './ui/Segmented';
import { Text } from './ui/Text';

const themeOptions: readonly { value: ThemePreference; label: string }[] = [
  { value: 'system', label: 'Sistema' },
  { value: 'light', label: 'Claro' },
  { value: 'dark', label: 'Oscuro' },
];

export function AccountScreen() {
  const { account, status } = useSession();
  const { preference, setPreference } = useTheme();
  const [leaving, setLeaving] = useState(false);
  const [error, setError] = useState<string | null>(null);

  async function signOut() {
    setLeaving(true);
    setError(null);
    // 'local' también funciona sin internet: borra la sesión de este teléfono.
    const { error: failure } = await requireSupabase().auth.signOut({ scope: 'local' });
    if (failure) {
      setError(authErrorMessage(failure));
      setLeaving(false);
    }
  }

  return (
    <Screen inTabs>
      <View>
        <Text variant="title">{account?.fullName || 'Tu cuenta'}</Text>
        <Text color="textMuted">{account?.email}</Text>
        {status === 'coach' && <Text color="link">Cuenta de coach</Text>}
      </View>
      <View style={{ gap: space.sm }}>
        <Text variant="heading">Apariencia</Text>
        <Segmented
          label="Apariencia"
          options={themeOptions}
          value={preference}
          onChange={setPreference}
        />
      </View>
      {error && <Text color="danger">{error}</Text>}
      <Button label="Cerrar sesión" variant="secondary" loading={leaving} onPress={signOut} />
    </Screen>
  );
}

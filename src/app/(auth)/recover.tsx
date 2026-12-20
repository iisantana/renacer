import * as Linking from 'expo-linking';
import { useRouter } from 'expo-router';
import { useState } from 'react';

import { Notice } from '@/components/Notice';
import { Wordmark } from '@/components/brand/Wordmark';
import { Button } from '@/components/ui/Button';
import { Screen } from '@/components/ui/Screen';
import { Text } from '@/components/ui/Text';
import { TextField } from '@/components/ui/TextField';
import { authErrorMessage } from '@/features/auth/authErrors';
import { fieldErrors, recoverSchema } from '@/features/auth/schemas';
import { requireSupabase } from '@/lib/supabase';

export default function Recover() {
  const router = useRouter();
  const [email, setEmail] = useState('');
  const [error, setError] = useState<string>();
  const [busy, setBusy] = useState(false);
  const [sent, setSent] = useState(false);

  async function submit() {
    const form = recoverSchema.safeParse({ email });
    if (!form.success) return setError(fieldErrors(form.error).email);
    setError(undefined);
    setBusy(true);
    const result = await requireSupabase().auth.resetPasswordForEmail(form.data.email, {
      redirectTo: Linking.createURL('reset-password'),
    });
    setBusy(false);
    if (result.error) setError(authErrorMessage(result.error));
    else setSent(true);
  }

  if (sent) {
    // No se revela si el correo tiene cuenta.
    return (
      <Notice
        title="Revisa tu correo"
        body="Si hay una cuenta con ese correo, recibirás un enlace para crear una contraseña nueva. Ábrelo en este mismo teléfono."
        action={{ label: 'Volver a iniciar sesión', onPress: () => router.replace('/login') }}
      />
    );
  }

  return (
    <Screen>
      <Wordmark size="small" />
      <Text variant="title">Recupera tu contraseña</Text>
      <Text color="textMuted">Te enviaremos un enlace para crear una nueva.</Text>
      <TextField
        label="Correo"
        value={email}
        onChangeText={setEmail}
        error={error}
        autoCapitalize="none"
        autoComplete="email"
        keyboardType="email-address"
        onSubmitEditing={submit}
      />
      <Button label="Enviar enlace" loading={busy} onPress={submit} />
    </Screen>
  );
}

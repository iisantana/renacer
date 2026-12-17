import { useLocalSearchParams, useRouter } from 'expo-router';
import { useEffect, useRef, useState } from 'react';

import { Notice } from '@/components/Notice';
import { Button } from '@/components/ui/Button';
import { Screen } from '@/components/ui/Screen';
import { Text } from '@/components/ui/Text';
import { TextField } from '@/components/ui/TextField';
import { authErrorMessage } from '@/features/auth/authErrors';
import { fieldErrors, resetSchema } from '@/features/auth/schemas';
import { requireSupabase } from '@/lib/supabase';

type LinkState = 'checking' | 'ready' | 'invalid';

export default function ResetPassword() {
  const router = useRouter();
  const { code } = useLocalSearchParams<{ code?: string }>();
  const [link, setLink] = useState<LinkState>(code ? 'checking' : 'invalid');
  const [password, setPassword] = useState('');
  const [error, setError] = useState<string>();
  const [busy, setBusy] = useState(false);
  const exchanged = useRef(false);

  useEffect(() => {
    // El código sirve una sola vez; evita canjearlo dos veces si el efecto se repite.
    if (!code || exchanged.current) return;
    exchanged.current = true;
    requireSupabase()
      .auth.exchangeCodeForSession(code)
      .then((result) => setLink(result.error ? 'invalid' : 'ready'))
      .catch(() => setLink('invalid'));
  }, [code]);

  async function submit() {
    const form = resetSchema.safeParse({ password });
    if (!form.success) return setError(fieldErrors(form.error).password);
    setError(undefined);
    setBusy(true);
    const result = await requireSupabase().auth.updateUser({ password: form.data.password });
    setBusy(false);
    if (result.error) setError(authErrorMessage(result.error));
    else router.replace('/');
  }

  if (link === 'checking') return <Notice title="Revisando el enlace…" body="Tomará un momento." />;
  if (link === 'invalid') {
    return (
      <Notice
        title="Este enlace ya no sirve"
        body="Pudo vencer, usarse antes o abrirse en otro teléfono. Pide uno nuevo desde «Olvidé mi contraseña»."
        action={{ label: 'Volver al inicio', onPress: () => router.replace('/') }}
      />
    );
  }
  return (
    <Screen>
      <Text variant="title">Crea una contraseña nueva</Text>
      <TextField
        label="Contraseña nueva"
        password
        value={password}
        onChangeText={setPassword}
        error={error}
        hint="Al menos 10 caracteres."
        autoComplete="new-password"
        onSubmitEditing={submit}
      />
      <Button label="Guardar contraseña" loading={busy} onPress={submit} />
    </Screen>
  );
}

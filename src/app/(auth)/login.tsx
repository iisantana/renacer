import { useRouter } from 'expo-router';
import { useState } from 'react';

import { Wordmark } from '@/components/brand/Wordmark';
import { Button } from '@/components/ui/Button';
import { Screen } from '@/components/ui/Screen';
import { Text } from '@/components/ui/Text';
import { TextField } from '@/components/ui/TextField';
import { authErrorMessage } from '@/features/auth/authErrors';
import { fieldErrors, loginSchema } from '@/features/auth/schemas';
import { requireSupabase } from '@/lib/supabase';

export default function Login() {
  const router = useRouter();
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [errors, setErrors] = useState<Record<string, string>>({});
  const [busy, setBusy] = useState(false);

  async function submit() {
    const form = loginSchema.safeParse({ email, password });
    if (!form.success) return setErrors(fieldErrors(form.error));
    setErrors({});
    setBusy(true);
    // Si resulta, SessionProvider cambia de estado y las guardas muestran la navegación correcta.
    const { error } = await requireSupabase().auth.signInWithPassword(form.data);
    setBusy(false);
    if (error) setErrors({ form: authErrorMessage(error) });
  }

  return (
    <Screen>
      <Wordmark size="small" />
      <Text variant="title">Inicia sesión</Text>
      <TextField
        label="Correo"
        value={email}
        onChangeText={setEmail}
        error={errors.email}
        autoCapitalize="none"
        autoComplete="email"
        keyboardType="email-address"
      />
      <TextField
        label="Contraseña"
        password
        value={password}
        onChangeText={setPassword}
        error={errors.password}
        autoComplete="current-password"
        onSubmitEditing={submit}
      />
      {errors.form && (
        <Text color="danger" accessibilityLiveRegion="polite">
          {errors.form}
        </Text>
      )}
      <Button label="Iniciar sesión" loading={busy} onPress={submit} />
      <Button label="Olvidé mi contraseña" variant="text" onPress={() => router.push('/recover')} />
      <Button label="Crear una cuenta" variant="text" onPress={() => router.replace('/register')} />
    </Screen>
  );
}

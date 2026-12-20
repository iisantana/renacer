import * as Linking from 'expo-linking';
import { useRouter } from 'expo-router';
import { useState } from 'react';

import { Notice } from '@/components/Notice';
import { Wordmark } from '@/components/brand/Wordmark';
import { Button } from '@/components/ui/Button';
import { Checkbox } from '@/components/ui/Checkbox';
import { Screen } from '@/components/ui/Screen';
import { Text } from '@/components/ui/Text';
import { TextField } from '@/components/ui/TextField';
import { authErrorMessage } from '@/features/auth/authErrors';
import { fieldErrors, POLICY_VERSION, registerSchema } from '@/features/auth/schemas';
import { requireSupabase } from '@/lib/supabase';

export default function Register() {
  const router = useRouter();
  const [fullName, setFullName] = useState('');
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [accepted, setAccepted] = useState(false);
  const [errors, setErrors] = useState<Record<string, string>>({});
  const [busy, setBusy] = useState(false);
  const [sentTo, setSentTo] = useState<string | null>(null);

  async function submit() {
    const form = registerSchema.safeParse({ fullName, email, password, accepted });
    if (!form.success) return setErrors(fieldErrors(form.error));
    setErrors({});
    setBusy(true);
    const { data, error } = await requireSupabase().auth.signUp({
      email: form.data.email,
      password: form.data.password,
      options: {
        data: { full_name: form.data.fullName, policy_version: POLICY_VERSION },
        emailRedirectTo: Linking.createURL('login'),
      },
    });
    setBusy(false);
    if (error) return setErrors({ form: authErrorMessage(error) });
    // Sin sesión = Supabase espera la confirmación por correo.
    if (!data.session) setSentTo(form.data.email);
  }

  if (sentTo) {
    return (
      <Notice
        title="Confirma tu correo"
        body={`Enviamos un enlace a ${sentTo}. Ábrelo y luego inicia sesión. Si no llega, revisa la carpeta de correo no deseado.`}
        action={{ label: 'Ir a iniciar sesión', onPress: () => router.replace('/login') }}
      />
    );
  }

  return (
    <Screen>
      <Wordmark size="small" />
      <Text variant="title">Crea tu cuenta</Text>
      <TextField
        label="Nombre"
        value={fullName}
        onChangeText={setFullName}
        error={errors.fullName}
        autoComplete="name"
      />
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
        hint="Al menos 10 caracteres."
        autoComplete="new-password"
      />
      <Checkbox
        checked={accepted}
        onChange={setAccepted}
        error={errors.accepted}
        label="Tengo 18 años o más y acepto los términos de uso y el tratamiento de mis datos personales para usar la aplicación."
      />
      {errors.form && (
        <Text color="danger" accessibilityLiveRegion="polite">
          {errors.form}
        </Text>
      )}
      <Button label="Crear cuenta" loading={busy} onPress={submit} />
      <Button label="Ya tengo cuenta" variant="text" onPress={() => router.replace('/login')} />
    </Screen>
  );
}

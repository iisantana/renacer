import { Figtree_400Regular, Figtree_600SemiBold } from '@expo-google-fonts/figtree';
import {
  SairaCondensed_600SemiBold,
  SairaCondensed_700Bold,
} from '@expo-google-fonts/saira-condensed';
import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import { useFonts } from 'expo-font';
import { Stack } from 'expo-router';
import * as SplashScreen from 'expo-splash-screen';
import { StatusBar } from 'expo-status-bar';
import { useEffect } from 'react';

import { Notice } from '@/components/Notice';
import { SessionProvider, useSession } from '@/features/auth/SessionProvider';
import { env } from '@/lib/env';
import { ThemeProvider, useTheme } from '@/theme/ThemeProvider';

void SplashScreen.preventAutoHideAsync();

const queryClient = new QueryClient({ defaultOptions: { queries: { retry: 1 } } });

export default function RootLayout() {
  return (
    <QueryClientProvider client={queryClient}>
      <ThemeProvider>
        <SessionProvider>
          <RootNavigator />
        </SessionProvider>
      </ThemeProvider>
    </QueryClientProvider>
  );
}

function RootNavigator() {
  const { colors, name } = useTheme();
  const { status, retry } = useSession();
  const [fontsLoaded, fontsError] = useFonts({
    Figtree_400Regular,
    Figtree_600SemiBold,
    SairaCondensed_600SemiBold,
    SairaCondensed_700Bold,
  });
  const ready = (fontsLoaded || !!fontsError) && status !== 'loading';

  useEffect(() => {
    if (ready) void SplashScreen.hideAsync();
  }, [ready]);

  if (!ready) return null;

  const statusBar = <StatusBar style={name === 'dark' ? 'light' : 'dark'} />;

  if (!env) {
    return (
      <>
        {statusBar}
        <Notice
          title="Falta conectar Supabase"
          body="Copia .env.example como .env.local, agrega la URL del proyecto y la clave publicable, y reinicia con «npx expo start --clear»."
        />
      </>
    );
  }
  if (status === 'error') {
    return (
      <>
        {statusBar}
        <Notice
          title="No pudimos cargar tu cuenta"
          body="Tu sesión sigue abierta. Revisa tu conexión a internet e inténtalo otra vez."
          action={{ label: 'Reintentar', onPress: retry }}
        />
      </>
    );
  }

  return (
    <>
      {statusBar}
      <Stack
        screenOptions={{
          headerShown: false,
          contentStyle: { backgroundColor: colors.background },
        }}
      >
        <Stack.Screen name="index" />
        <Stack.Protected guard={status === 'signedOut'} redirectTo="index">
          <Stack.Screen name="(auth)" />
        </Stack.Protected>
        <Stack.Protected guard={status === 'client'} redirectTo="index">
          <Stack.Screen name="(client)" />
        </Stack.Protected>
        <Stack.Protected guard={status === 'coach'} redirectTo="index">
          <Stack.Screen name="(coach)" />
        </Stack.Protected>
        {/* Fuera de las guardas: el enlace del correo crea una sesión a mitad del flujo. */}
        <Stack.Screen name="reset-password" />
      </Stack>
    </>
  );
}

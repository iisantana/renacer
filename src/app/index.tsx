import { Redirect } from 'expo-router';

import { useSession } from '@/features/auth/SessionProvider';

/** Punto único de entrada: envía a cada persona a su navegación. */
export default function Index() {
  const { status } = useSession();
  if (status === 'client') return <Redirect href="/home" />;
  if (status === 'coach') return <Redirect href="/coach" />;
  return <Redirect href="/welcome" />;
}

import { useRouter } from 'expo-router';

import { Notice } from '@/components/Notice';

export default function NotFound() {
  const router = useRouter();
  return (
    <Notice
      title="No encontramos esta pantalla"
      body="El enlace puede estar incompleto o ser de una versión anterior."
      action={{ label: 'Volver al inicio', onPress: () => router.replace('/') }}
    />
  );
}

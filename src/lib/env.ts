import { z } from 'zod';

const schema = z.object({
  supabaseUrl: z.url(),
  // Rechaza una clave secreta puesta por error: quedaría visible para cualquiera que abra el APK.
  supabaseKey: z
    .string()
    .min(20)
    .refine((key) => !key.startsWith('sb_secret_') && !isServiceRoleJwt(key), {
      message: 'Es una clave secreta. Usa la clave publicable.',
    }),
});

export function isServiceRoleJwt(key: string): boolean {
  const payload = key.split('.')[1];
  if (!payload) return false;
  try {
    const json = atob(payload.replace(/-/g, '+').replace(/_/g, '/'));
    return (JSON.parse(json) as { role?: string }).role === 'service_role';
  } catch {
    return false;
  }
}

export function parseEnv(url: string | undefined, key: string | undefined) {
  return schema.safeParse({ supabaseUrl: url, supabaseKey: key });
}

// Expo reemplaza estas expresiones al compilar: deben escribirse completas.
const result = parseEnv(
  process.env.EXPO_PUBLIC_SUPABASE_URL,
  process.env.EXPO_PUBLIC_SUPABASE_PUBLISHABLE_KEY,
);
export const env = result.success ? result.data : null;

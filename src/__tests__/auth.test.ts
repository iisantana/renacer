import { authErrorMessage } from '@/features/auth/authErrors';
import { fieldErrors, registerSchema } from '@/features/auth/schemas';
import { resolveStatus, type Account } from '@/features/auth/SessionProvider';
import { parseEnv } from '@/lib/env';

const account = (roles: Account['roles']): Account => ({ id: '1', fullName: '', email: '', roles });
const base = { restoring: false, hasSession: true, account: null, failed: false };

test('cada estado lleva a una sola navegación', () => {
  expect(resolveStatus({ ...base, restoring: true })).toBe('loading');
  expect(resolveStatus({ ...base, hasSession: false })).toBe('signedOut');
  expect(resolveStatus(base)).toBe('loading');
  expect(resolveStatus({ ...base, failed: true })).toBe('error');
  expect(resolveStatus({ ...base, account: account(['user']) })).toBe('client');
  expect(resolveStatus({ ...base, account: account(['user', 'trainer']) })).toBe('coach');
});

test('el registro exige consentimiento y normaliza el correo', () => {
  const form = { fullName: 'Ana', email: ' ANA@Correo.CL ', password: 'clave-larga-1' };
  const rejected = registerSchema.safeParse({ ...form, accepted: false });
  expect(rejected.success).toBe(false);
  if (!rejected.success) expect(Object.keys(fieldErrors(rejected.error))).toEqual(['accepted']);
  expect(registerSchema.parse({ ...form, accepted: true }).email).toBe('ana@correo.cl');
});

test('rechaza claves secretas de Supabase en la app', () => {
  const url = 'https://demo.supabase.co';
  const jwt = (role: string) => `x.${btoa(JSON.stringify({ role }))}.firma-de-ejemplo`;
  expect(parseEnv(url, 'sb_publishable_0123456789abcdef').success).toBe(true);
  expect(parseEnv(url, jwt('anon')).success).toBe(true);
  expect(parseEnv(url, 'sb_secret_0123456789abcdef').success).toBe(false);
  expect(parseEnv(url, jwt('service_role')).success).toBe(false);
  expect(parseEnv(undefined, undefined).success).toBe(false);
});

test('nunca muestra errores técnicos en inglés', () => {
  expect(authErrorMessage({ code: 'invalid_credentials' })).toMatch(/no coinciden/);
  expect(authErrorMessage(new Error('fetch failed'))).toMatch(/Inténtalo otra vez/);
});

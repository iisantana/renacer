import { z } from 'zod';

/** Versión de los textos legales aceptados al registrarse (AAAA-MM). */
export const POLICY_VERSION = '2026-12';

const email = z.string().trim().toLowerCase().pipe(z.email('Escribe un correo válido.'));
const newPassword = z
  .string()
  .min(10, 'Usa al menos 10 caracteres.')
  .max(72, 'Usa 72 caracteres o menos.');

export const loginSchema = z.object({
  email,
  password: z.string().min(1, 'Escribe tu contraseña.'),
});
export const registerSchema = z.object({
  fullName: z.string().trim().min(2, 'Escribe tu nombre.').max(120, 'El nombre es muy largo.'),
  email,
  password: newPassword,
  accepted: z.literal(true, { error: 'Debes aceptar para crear tu cuenta.' }),
});
export const recoverSchema = z.object({ email });
export const resetSchema = z.object({ password: newPassword });

/** Primer error de cada campo, listo para mostrar bajo el control. */
export function fieldErrors(error: z.ZodError): Record<string, string> {
  const result: Record<string, string> = {};
  for (const issue of error.issues) result[String(issue.path[0])] ??= issue.message;
  return result;
}

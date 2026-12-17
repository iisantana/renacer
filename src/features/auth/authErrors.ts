const messages: Record<string, string> = {
  invalid_credentials: 'El correo o la contraseña no coinciden. Revísalos e inténtalo otra vez.',
  email_not_confirmed: 'Falta confirmar tu correo. Abre el enlace que te enviamos.',
  user_already_exists: 'Ya hay una cuenta con ese correo. Inicia sesión o recupera tu contraseña.',
  email_exists: 'Ya hay una cuenta con ese correo. Inicia sesión o recupera tu contraseña.',
  weak_password: 'Esa contraseña es fácil de adivinar. Usa una más larga o menos común.',
  same_password: 'La contraseña nueva debe ser distinta de la anterior.',
  over_email_send_rate_limit: 'Enviamos varios correos seguidos. Espera unos minutos y reintenta.',
  over_request_rate_limit: 'Hubo muchos intentos seguidos. Espera unos minutos y reintenta.',
  flow_state_expired: 'El enlace venció. Pide uno nuevo.',
  flow_state_not_found: 'El enlace ya se usó o se abrió en otro teléfono. Pide uno nuevo.',
  bad_code_verifier: 'Abre el enlace en el mismo teléfono donde lo pediste.',
};

export function authErrorMessage(error: unknown): string {
  const { code, name } = (error ?? {}) as { code?: string; name?: string };
  if (code && messages[code]) return messages[code];
  if (name === 'AuthRetryableFetchError') {
    return 'No pudimos conectar. Revisa tu conexión a internet e inténtalo otra vez.';
  }
  return 'No pudimos completar la acción. Inténtalo otra vez en un momento.';
}

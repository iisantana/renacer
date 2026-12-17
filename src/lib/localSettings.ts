import Storage from 'expo-sqlite/kv-store';

/** Preferencias NO sensibles del teléfono. La sesión va en secureStorage. */
export const localSettings = {
  get: (key: string): string | null => Storage.getItemSync(key),
  set: (key: string, value: string) => Storage.setItemSync(key, value),
};

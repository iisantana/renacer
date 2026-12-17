/** La versión web solo se usa para revisar el diseño durante el desarrollo. */
export const localSettings = {
  get: (key: string): string | null => {
    try {
      return window.localStorage.getItem(key);
    } catch {
      return null;
    }
  },
  set: (key: string, value: string) => {
    try {
      window.localStorage.setItem(key, value);
    } catch {
      // Sin almacenamiento disponible la preferencia dura lo que dure la pestaña.
    }
  },
};

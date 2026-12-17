import { createChunkedStorage } from '@/lib/chunkedStorage';

function memoryStore() {
  const data = new Map<string, string>();
  let failAfter = Infinity;
  return {
    data,
    failNextWritesAfter: (n: number) => (failAfter = n),
    getItemAsync: async (key: string) => data.get(key) ?? null,
    setItemAsync: async (key: string, value: string) => {
      if (failAfter-- <= 0) throw new Error('sin espacio');
      if (new TextEncoder().encode(value).length > 2048) throw new Error('valor muy grande');
      data.set(key, value);
    },
    deleteItemAsync: async (key: string) => void data.delete(key),
  };
}

test('guarda y recupera sesiones grandes con caracteres multibyte', async () => {
  const store = memoryStore();
  const storage = createChunkedStorage(store);
  const value = 'ñ€💪'.repeat(2000);
  await storage.setItem('sesion', value);
  expect(await storage.getItem('sesion')).toBe(value);
});

test('reemplazar por un valor menor no deja restos', async () => {
  const store = memoryStore();
  const storage = createChunkedStorage(store);
  await storage.setItem('sesion', 'a'.repeat(5000));
  await storage.setItem('sesion', 'b');
  expect(await storage.getItem('sesion')).toBe('b');
  expect(store.data.size).toBe(2);
  await storage.removeItem('sesion');
  expect(store.data.size).toBe(0);
});

test('si la escritura falla a medias conserva la sesión anterior', async () => {
  const store = memoryStore();
  const storage = createChunkedStorage(store);
  await storage.setItem('sesion', 'x'.repeat(1500));
  store.failNextWritesAfter(1);
  await expect(storage.setItem('sesion', 'y'.repeat(3000))).rejects.toThrow('sin espacio');
  expect(await storage.getItem('sesion')).toBe('x'.repeat(1500));
});

test('cerrar sesión durante un guardado no la resucita', async () => {
  const storage = createChunkedStorage(memoryStore());
  await Promise.all([storage.setItem('sesion', 'z'.repeat(3000)), storage.removeItem('sesion')]);
  expect(await storage.getItem('sesion')).toBeNull();
});

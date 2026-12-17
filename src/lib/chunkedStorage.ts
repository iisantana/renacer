/**
 * Android Keystore no está pensado para valores grandes (~2 KB) y una sesión de Supabase los supera.
 * Se guarda en trozos. Cada escritura usa una generación nueva y el índice se actualiza al final:
 * si la app se cierra a medias, sigue valiendo la sesión anterior completa.
 */
export type KeyValueStore = {
  getItemAsync(key: string): Promise<string | null>;
  setItemAsync(key: string, value: string): Promise<void>;
  deleteItemAsync(key: string): Promise<void>;
};

// En caracteres: aun si todos ocuparan 3 bytes, cada trozo queda bajo 2 KB.
const CHUNK = 600;

type Index = { generation: number; count: number };

export function createChunkedStorage(store: KeyValueStore) {
  const partKey = (key: string, generation: number, i: number) => `${key}.${generation}.${i}`;

  async function readIndex(key: string): Promise<Index | null> {
    const raw = await store.getItemAsync(key);
    const match = raw?.match(/^(\d+):(\d+)$/);
    return match ? { generation: Number(match[1]), count: Number(match[2]) } : null;
  }
  async function removeParts(key: string, index: Index) {
    for (let i = 0; i < index.count; i++) {
      await store.deleteItemAsync(partKey(key, index.generation, i));
    }
  }

  // Serializa escrituras: un refresh de token y un cierre de sesión no deben entrelazarse.
  let queue: Promise<unknown> = Promise.resolve();
  function enqueue<T>(task: () => Promise<T>): Promise<T> {
    const next = queue.then(task, task);
    queue = next.catch(() => undefined);
    return next;
  }

  return {
    getItem: (key: string) =>
      enqueue(async () => {
        const index = await readIndex(key);
        if (!index) return null;
        let value = '';
        for (let i = 0; i < index.count; i++) {
          const part = await store.getItemAsync(partKey(key, index.generation, i));
          if (part === null) return null;
          value += part;
        }
        return value;
      }),
    setItem: (key: string, value: string) =>
      enqueue(async () => {
        const previous = await readIndex(key);
        const generation = ((previous?.generation ?? 0) + 1) % 1000;
        const count = Math.ceil(value.length / CHUNK);
        for (let i = 0; i < count; i++) {
          await store.setItemAsync(
            partKey(key, generation, i),
            value.slice(i * CHUNK, (i + 1) * CHUNK),
          );
        }
        await store.setItemAsync(key, `${generation}:${count}`);
        if (previous) await removeParts(key, previous);
      }),
    removeItem: (key: string) =>
      enqueue(async () => {
        const index = await readIndex(key);
        await store.deleteItemAsync(key);
        if (index) await removeParts(key, index);
      }),
  };
}

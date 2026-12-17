import { createClient } from '@supabase/supabase-js';
import { AppState, Platform } from 'react-native';

import type { Database } from './database.types';
import { env } from './env';
import { secureStorage } from './secureStorage';

export const supabase = env
  ? createClient<Database>(env.supabaseUrl, env.supabaseKey, {
      auth: {
        storage: secureStorage,
        flowType: 'pkce',
        autoRefreshToken: true,
        persistSession: true,
        detectSessionInUrl: false,
      },
    })
  : null;

/** Cliente garantizado: las pantallas solo se montan cuando la configuración existe. */
export function requireSupabase() {
  if (!supabase) throw new Error('Faltan las variables de entorno de Supabase');
  return supabase;
}

// Renueva el token solo con la app en primer plano.
if (supabase && Platform.OS !== 'web') {
  AppState.addEventListener('change', (state) => {
    if (state === 'active') supabase.auth.startAutoRefresh();
    else supabase.auth.stopAutoRefresh();
  });
}

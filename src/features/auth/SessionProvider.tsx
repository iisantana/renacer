import type { Session } from '@supabase/supabase-js';
import { useQuery, useQueryClient } from '@tanstack/react-query';
import { createContext, use, useEffect, useMemo, useRef, useState, type ReactNode } from 'react';

import { supabase } from '@/lib/supabase';

import type { RoleCode } from './roles';

export type Account = { id: string; fullName: string; email: string; roles: RoleCode[] };
/** 'error' = hay sesión, pero no se pudo leer la cuenta (por ejemplo, sin internet). */
export type SessionStatus = 'loading' | 'signedOut' | 'error' | 'client' | 'coach';

type SessionValue = { status: SessionStatus; account: Account | null; retry: () => void };
const SessionContext = createContext<SessionValue | null>(null);

export function resolveStatus(input: {
  restoring: boolean;
  hasSession: boolean;
  account: Account | null;
  failed: boolean;
}): SessionStatus {
  if (input.restoring) return 'loading';
  if (!input.hasSession) return 'signedOut';
  if (input.account) return input.account.roles.includes('trainer') ? 'coach' : 'client';
  return input.failed ? 'error' : 'loading';
}

async function loadAccount(session: Session): Promise<Account> {
  const client = supabase!;
  const id = session.user.id;
  const [profile, roles] = await Promise.all([
    client.from('profiles').select('full_name').eq('id', id).single(),
    client.from('user_roles').select('role').eq('user_id', id),
  ]);
  if (profile.error) throw profile.error;
  if (roles.error) throw roles.error;
  return {
    id,
    fullName: profile.data.full_name,
    email: session.user.email ?? '',
    roles: roles.data.map((row) => row.role as RoleCode),
  };
}

export function SessionProvider({ children }: { children: ReactNode }) {
  const queryClient = useQueryClient();
  const [session, setSession] = useState<Session | null>(null);
  const [restoring, setRestoring] = useState(supabase !== null);
  const lastUser = useRef<string | null>(null);

  useEffect(() => {
    if (!supabase) return;
    // Emite INITIAL_SESSION al suscribirse, por lo que no hace falta llamar a getSession().
    const { data } = supabase.auth.onAuthStateChange((_event, next) => {
      const userId = next?.user.id ?? null;
      // Al cambiar de persona no debe quedar en memoria nada de la anterior.
      if (lastUser.current && lastUser.current !== userId) queryClient.clear();
      lastUser.current = userId;
      setSession(next);
      setRestoring(false);
    });
    return () => data.subscription.unsubscribe();
  }, [queryClient]);

  const userId = session?.user.id;
  // El rol solo decide qué navegación se muestra; los datos los protege RLS en el servidor.
  const { data, isError, refetch } = useQuery({
    queryKey: ['account', userId],
    queryFn: () => loadAccount(session!),
    enabled: !!userId,
    staleTime: 5 * 60_000,
  });

  const value = useMemo<SessionValue>(() => {
    const account = data ?? null;
    return {
      account,
      retry: () => void refetch(),
      status: resolveStatus({ restoring, hasSession: !!userId, account, failed: isError }),
    };
  }, [data, isError, refetch, restoring, userId]);

  return <SessionContext value={value}>{children}</SessionContext>;
}

export function useSession() {
  const value = use(SessionContext);
  if (!value) throw new Error('useSession debe usarse dentro de SessionProvider');
  return value;
}

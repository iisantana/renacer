import { createContext, use, useCallback, useMemo, useState, type ReactNode } from 'react';
import { useColorScheme } from 'react-native';

import { localSettings } from '@/lib/localSettings';

import { themes, type Colors, type ThemeName } from './tokens';

export type ThemePreference = 'system' | ThemeName;
const KEY = 'theme';

type ThemeValue = {
  colors: Colors;
  name: ThemeName;
  preference: ThemePreference;
  setPreference: (value: ThemePreference) => void;
};
const ThemeContext = createContext<ThemeValue | null>(null);

function readPreference(): ThemePreference {
  const saved = localSettings.get(KEY);
  return saved === 'light' || saved === 'dark' ? saved : 'system';
}

export function ThemeProvider({ children }: { children: ReactNode }) {
  const system = useColorScheme();
  const [preference, setState] = useState<ThemePreference>(readPreference);

  const setPreference = useCallback((value: ThemePreference) => {
    localSettings.set(KEY, value);
    setState(value);
  }, []);

  const name: ThemeName =
    preference === 'system' ? (system === 'light' ? 'light' : 'dark') : preference;
  const value = useMemo(
    () => ({ colors: themes[name], name, preference, setPreference }),
    [name, preference, setPreference],
  );
  return <ThemeContext value={value}>{children}</ThemeContext>;
}

export function useTheme() {
  const value = use(ThemeContext);
  if (!value) throw new Error('useTheme debe usarse dentro de ThemeProvider');
  return value;
}

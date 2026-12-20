import { Tabs } from 'expo-router';
import type { LucideIcon } from 'lucide-react-native';
import { useSafeAreaInsets } from 'react-native-safe-area-context';

import { useTheme } from '@/theme/ThemeProvider';
import { fonts } from '@/theme/tokens';

export type TabItem = { name: string; title: string; icon: LucideIcon };

/** Barra inferior compartida por la navegación de cliente y la de coach. */
export function AppTabs({ items }: { items: readonly TabItem[] }) {
  const { colors } = useTheme();
  const { bottom } = useSafeAreaInsets();
  return (
    <Tabs
      screenOptions={{
        headerShown: false,
        tabBarActiveTintColor: colors.link,
        sceneStyle: { backgroundColor: colors.background },
        tabBarInactiveTintColor: colors.textMuted,
        tabBarStyle: {
          backgroundColor: colors.surface,
          borderTopColor: colors.border,
          height: 68 + bottom,
          paddingTop: 6,
          paddingBottom: bottom + 6,
        },
        tabBarLabelStyle: { fontFamily: fonts.strong, fontSize: 12, lineHeight: 16 },
      }}
    >
      {items.map(({ name, title, icon: Icon }) => (
        <Tabs.Screen
          key={name}
          name={name}
          options={{ title, tabBarIcon: ({ color }) => <Icon color={color} size={24} /> }}
        />
      ))}
    </Tabs>
  );
}

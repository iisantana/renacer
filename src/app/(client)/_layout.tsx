import { ChartLine, ClipboardList, Dumbbell, House, User } from 'lucide-react-native';

import { AppTabs, type TabItem } from '@/components/AppTabs';

const items: readonly TabItem[] = [
  { name: 'home', title: 'Inicio', icon: House },
  { name: 'routines', title: 'Rutinas', icon: ClipboardList },
  { name: 'exercises', title: 'Ejercicios', icon: Dumbbell },
  { name: 'progress', title: 'Progreso', icon: ChartLine },
  { name: 'account', title: 'Perfil', icon: User },
];

export default function ClientLayout() {
  return <AppTabs items={items} />;
}

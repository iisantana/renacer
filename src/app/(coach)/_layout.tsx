import { CalendarDays, ClipboardList, House, User, Users } from 'lucide-react-native';

import { AppTabs, type TabItem } from '@/components/AppTabs';

const items: readonly TabItem[] = [
  { name: 'coach/index', title: 'Inicio', icon: House },
  { name: 'coach/clients', title: 'Clientes', icon: Users },
  { name: 'coach/routines', title: 'Rutinas', icon: ClipboardList },
  { name: 'coach/calendar', title: 'Agenda', icon: CalendarDays },
  { name: 'coach/account', title: 'Cuenta', icon: User },
];

export default function CoachLayout() {
  return <AppTabs items={items} />;
}

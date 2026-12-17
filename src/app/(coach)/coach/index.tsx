import { PendingStage } from '@/components/PendingStage';

export default function CoachHome() {
  return (
    <PendingStage
      title="Panel de coach"
      stage={3}
      scope="Clientes por revisar, solicitudes de sesión y rutinas por vencer."
    />
  );
}

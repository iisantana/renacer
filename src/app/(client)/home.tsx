import { PendingStage } from '@/components/PendingStage';

export default function Home() {
  return (
    <PendingStage
      title="Inicio"
      stage={2}
      scope="Entrenamiento de hoy, sesión interrumpida, racha semanal y accesos directos."
    />
  );
}

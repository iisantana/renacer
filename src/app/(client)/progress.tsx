import { PendingStage } from '@/components/PendingStage';

export default function Progress() {
  return (
    <PendingStage
      title="Progreso"
      stage={2}
      scope="Historial, récords, medidas corporales y gráficos por período."
    />
  );
}

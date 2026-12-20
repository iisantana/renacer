import { Card } from './ui/Card';
import { Screen } from './ui/Screen';
import { Text } from './ui/Text';

/** Reserva la ruta sin simular funciones: no lleva botones ni datos de ejemplo. */
export function PendingStage({
  title,
  stage,
  scope,
}: {
  title: string;
  stage: number;
  scope: string;
}) {
  return (
    <Screen inTabs>
      <Text variant="title">{title}</Text>
      <StageCard stage={stage} scope={scope} />
    </Screen>
  );
}

export function StageCard({ stage, scope }: { stage: number; scope: string }) {
  return (
    <Card>
      <Text variant="overline" color="link">
        PRÓXIMAMENTE
      </Text>
      <Text variant="heading">Se construye en la Etapa {stage}</Text>
      <Text color="textMuted">{scope}</Text>
    </Card>
  );
}

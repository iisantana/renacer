import { Button } from './ui/Button';
import { Screen } from './ui/Screen';
import { Text } from './ui/Text';

type Props = { title: string; body: string; action?: { label: string; onPress: () => void } };

export function Notice({ title, body, action }: Props) {
  return (
    <Screen>
      <Text variant="title">{title}</Text>
      <Text color="textMuted">{body}</Text>
      {action && <Button {...action} />}
    </Screen>
  );
}

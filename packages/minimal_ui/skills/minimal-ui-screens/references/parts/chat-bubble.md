# Chat bubble: `MinimalMessageBubble`

A chat bubble holds one message of a conversation, on the side of the person who sent it.

**Use it** for messages people write to each other, and for what a person and an assistant say.

**Use instead:**

- [`MinimalListTile`](list-row.md) for a list of conversations.
- [`MinimalTimeline`](timeline.md) for events that are not messages.
- [`MinimalArrivingText`](arriving-text.md) for words that are still being written.

## How it is made

`MinimalMessageBubble(…)`

- `required String text`: The message.
- `bool outgoing = false`: Whether it is yours: at the end of the line, in your colour.
- `RawChatRunPosition position = RawChatRunPosition.single`: Its place in a run from one sender (RawChatRunPosition): single, first, middle or last.
- `String? sender`: The sender's name, over the first incoming message of a run.
- `DateTime? time`: When it was sent, under the last of a run.
- `RawChatStatus? status`: What became of yours (RawChatStatus): sending, sent, delivered, read or failed.
- `VoidCallback? onRetry`: Adds Try again to a message that was not sent.
- `bool? alwaysUse24HourFormat`: Whether the time prints on a 24-hour clock; null follows the platform.

## Its pieces

`MinimalButtonVariant`: `primary`, `secondary`, `ghost`, `destructive`

Used with it: [`MinimalButton`](button.md), [`MinimalIconButton`](icon-button.md).

## Read a conversation

Ana sends two messages, then you reply twice. Your first reply was read; the second was not sent and offers Try again. Long press or right click a message to open its menu: Copy, Reply, Delete, and Try again for the one that failed.

```dart
import 'package:minimal_ui/minimal_ui.dart';

class ReadConversation extends StatefulWidget {
  const ReadConversation({super.key});

  @override
  State<ReadConversation> createState() => _ReadConversationState();
}

class _ReadConversationState extends State<ReadConversation> {
  // Whether the message that was not sent went on a second try.
  var sent = false;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 4,
      children: [
        MinimalMessageBubble(
          text: 'Are we still on for tonight?',
          position: RawChatRunPosition.first,
          sender: 'Ana',
          time: DateTime(2026, 11, 12, 18, 1),
        ),
        MinimalMessageBubble(
          text: 'I booked the table for six.',
          position: RawChatRunPosition.last,
          sender: 'Ana',
          time: DateTime(2026, 11, 12, 18, 2),
        ),
        const SizedBox(height: 8),
        MinimalMessageBubble(
          text: 'Yes, see you at six',
          outgoing: true,
          position: RawChatRunPosition.first,
          time: DateTime(2026, 11, 12, 18, 4),
          status: RawChatStatus.read,
        ),
        MinimalMessageBubble(
          text: "I'll bring the tickets",
          outgoing: true,
          position: RawChatRunPosition.last,
          time: DateTime(2026, 11, 12, 18, 5),
          status: sent ? RawChatStatus.sent : RawChatStatus.failed,
          onRetry: () => setState(() => sent = true),
        ),
      ],
    ),
  );
}
```

## Compare answers

An answer from an assistant keeps its earlier versions. Try again adds one and shows it, and the arrows under the message go between them. Your app decides what a version is; the row is a few buttons and a text.

```dart
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:minimal_ui/minimal_ui.dart';

class CompareAnswers extends StatefulWidget {
  const CompareAnswers({super.key});

  @override
  State<CompareAnswers> createState() => _CompareAnswersState();
}

class _CompareAnswersState extends State<CompareAnswers> {
  // Your app asks its assistant; here the next answer is ready.
  static const _answers = [
    'Take the 9:40 train. You are there by noon, with one change.',
    'The 10:15 train is direct. It arrives at 12:30.',
    'Leave at 8:55 for the quietest train. You arrive at 11:20.',
  ];

  // How many answers there are, and which one shows.
  var count = 2;
  var shown = 1;

  void tryAgain() => setState(() => shown = count++);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MinimalMessageBubble(
            outgoing: true,
            text: 'Which train do I take on Friday?',
            time: DateTime(2026, 11, 12, 18, 1),
          ),
          const SizedBox(height: 8),
          MinimalMessageBubble(
            text: _answers[shown % _answers.length],
            sender: 'Assistant',
            time: DateTime(2026, 11, 12, 18, 2),
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              MinimalIconButton(
                const Icon(LucideIcons.chevronLeftDir),
                semanticLabel: 'Previous answer',
                onPressed: shown == 0 ? null : () => setState(() => shown--),
              ),
              // A screen reader hears it whenever it changes.
              Semantics(
                liveRegion: true,
                child: Text(
                  '${shown + 1} of $count',
                  semanticsLabel: 'Answer ${shown + 1} of $count',
                ),
              ),
              MinimalIconButton(
                const Icon(LucideIcons.chevronRightDir),
                semanticLabel: 'Next answer',
                onPressed: shown == count - 1
                    ? null
                    : () => setState(() => shown++),
              ),
              MinimalButton(
                variant: MinimalButtonVariant.ghost,
                onPressed: tryAgain,
                child: const Text('Try again'),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
```

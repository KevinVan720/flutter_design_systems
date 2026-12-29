# Chat bubble: `PolariscopeChatBubble`

A chat bubble holds one message of a conversation, on the side of the person who sent it.

**Use it** for messages people write to each other, and for what a person and an assistant say.

**Use instead:**

- [`PolariscopeListTile`](list-row.md) for a list of conversations.
- [`PolariscopeTimeline`](timeline.md) for events that are not messages.
- [`PolariscopeArrivingText`](arriving-text.md) for words that are still being written.

## How it is made

`PolariscopeChatBubble(…)`

- `required PolariscopeChatSide side`: Whose message it is.
- `required String text`: The message.
- `PolariscopeChatRunPosition position = PolariscopeChatRunPosition.single`: Where it falls in a run from one sender.
- `String? sender`: Who sent it, over the first of their run.
- `DateTime? time`: When it was sent, under the last of a run.
- `PolariscopeChatStatus? status`: Where a message you sent stands.
- `VoidCallback? onRetry`: Sends a failed message again.
- `bool? alwaysUse24HourFormat`: Whether times read 24-hour; the platform's way when null.

Used with it: [`PolariscopeButton`](button.md), [`PolariscopeIcon`](plastic.md), [`PolariscopeIconButton`](icon-button.md).

## Read a conversation

Ana sends two messages, then you reply twice. Your first reply was read; the second was not sent and offers Try again. Long press or right click a message to open its menu: Copy, Reply, Delete, and Try again for the one that failed.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 4,
        children: [
          PolariscopeChatBubble(
            side: PolariscopeChatSide.incoming,
            text: 'Are we still on for tonight?',
            position: PolariscopeChatRunPosition.first,
            sender: 'Ana',
            time: DateTime(2026, 11, 12, 18, 1),
          ),
          PolariscopeChatBubble(
            side: PolariscopeChatSide.incoming,
            text: 'I booked the table for six.',
            position: PolariscopeChatRunPosition.last,
            sender: 'Ana',
            time: DateTime(2026, 11, 12, 18, 2),
          ),
          const SizedBox(height: 8),
          PolariscopeChatBubble(
            side: PolariscopeChatSide.outgoing,
            text: 'Yes, see you at six',
            position: PolariscopeChatRunPosition.first,
            time: DateTime(2026, 11, 12, 18, 4),
            status: PolariscopeChatStatus.read,
          ),
          PolariscopeChatBubble(
            side: PolariscopeChatSide.outgoing,
            text: "I'll bring the tickets",
            position: PolariscopeChatRunPosition.last,
            time: DateTime(2026, 11, 12, 18, 5),
            status: sent
                ? PolariscopeChatStatus.sent
                : PolariscopeChatStatus.failed,
            onRetry: () => setState(() => sent = true),
          ),
        ],
      ),
    ),
  );
}
```

## Compare answers

An answer from an assistant keeps its earlier versions. Try again adds one and shows it, and the arrows under the message go between them. Your app decides what a version is; the row is a few buttons and a text.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
          PolariscopeChatBubble(
            side: PolariscopeChatSide.outgoing,
            text: 'Which train do I take on Friday?',
            time: DateTime(2026, 11, 12, 18, 1),
          ),
          const SizedBox(height: 8),
          PolariscopeChatBubble(
            side: PolariscopeChatSide.incoming,
            text: _answers[shown % _answers.length],
            sender: 'Assistant',
            time: DateTime(2026, 11, 12, 18, 2),
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              PolariscopeIconButton(
                icon: const PolariscopeIcon(PolariscopeIcons.chevronStart),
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
              PolariscopeIconButton(
                icon: const PolariscopeIcon(PolariscopeIcons.chevronEnd),
                semanticLabel: 'Next answer',
                onPressed: shown == count - 1
                    ? null
                    : () => setState(() => shown++),
              ),
              PolariscopeButton.text(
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

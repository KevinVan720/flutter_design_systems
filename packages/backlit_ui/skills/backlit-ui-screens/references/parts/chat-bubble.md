# Chat bubble: `BacklitChatBubble`

A chat bubble holds one message of a conversation, on the side of the person who sent it.

**Use it** for messages people write to each other, and for what a person and an assistant say.

**Use instead:**

- [`BacklitListTile`](list-row.md) for a list of conversations.
- [`BacklitTimeline`](timeline.md) for events that are not messages.
- [`BacklitArrivingText`](arriving-text.md) for words that are still being written.

## How it is made

`BacklitChatBubble(…)`

- `required BacklitChatSide side`: Whose message it is.
- `required String text`: The message.
- `BacklitChatRunPosition position = BacklitChatRunPosition.single`: Where it falls in a run from one sender.
- `String? sender`: Who sent it, over the first of their run.
- `DateTime? time`: When it was sent, under the last of a run.
- `BacklitChatStatus? status`: Where a message you sent stands.
- `VoidCallback? onRetry`: Sends a failed message again.
- `bool? alwaysUse24HourFormat`: Whether times read 24-hour; the platform's way when null.

Used with it: [`BacklitButton`](button.md), [`BacklitIcon`](page.md), [`BacklitIconButton`](icon-button.md).

## Read a conversation

Ana sends two messages, then you reply twice. Your first reply was read; the second was not sent and offers Try again. Long press or right click a message to open its menu: Copy, Reply, Delete, and Try again for the one that failed.

```dart
import 'package:backlit_ui/backlit_ui.dart';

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
          BacklitChatBubble(
            side: BacklitChatSide.incoming,
            text: 'Are we still on for tonight?',
            position: BacklitChatRunPosition.first,
            sender: 'Ana',
            time: DateTime(2026, 11, 12, 18, 1),
          ),
          BacklitChatBubble(
            side: BacklitChatSide.incoming,
            text: 'I booked the table for six.',
            position: BacklitChatRunPosition.last,
            sender: 'Ana',
            time: DateTime(2026, 11, 12, 18, 2),
          ),
          const SizedBox(height: 8),
          BacklitChatBubble(
            side: BacklitChatSide.outgoing,
            text: 'Yes, see you at six',
            position: BacklitChatRunPosition.first,
            time: DateTime(2026, 11, 12, 18, 4),
            status: BacklitChatStatus.read,
          ),
          BacklitChatBubble(
            side: BacklitChatSide.outgoing,
            text: "I'll bring the tickets",
            position: BacklitChatRunPosition.last,
            time: DateTime(2026, 11, 12, 18, 5),
            status: sent ? BacklitChatStatus.sent : BacklitChatStatus.failed,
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
import 'package:backlit_ui/backlit_ui.dart';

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
          BacklitChatBubble(
            side: BacklitChatSide.outgoing,
            text: 'Which train do I take on Friday?',
            time: DateTime(2026, 11, 12, 18, 1),
          ),
          const SizedBox(height: 8),
          BacklitChatBubble(
            side: BacklitChatSide.incoming,
            text: _answers[shown % _answers.length],
            sender: 'Assistant',
            time: DateTime(2026, 11, 12, 18, 2),
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              BacklitIconButton.plain(
                icon: const BacklitIcon(BacklitIcons.chevronStart),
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
              BacklitIconButton.plain(
                icon: const BacklitIcon(BacklitIcons.chevronEnd),
                semanticLabel: 'Next answer',
                onPressed: shown == count - 1
                    ? null
                    : () => setState(() => shown++),
              ),
              BacklitButton.text(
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

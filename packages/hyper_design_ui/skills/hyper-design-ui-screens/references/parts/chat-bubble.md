# Chat bubble: `HyperChatBubble`

A chat bubble holds one message of a conversation, on the side of the person who sent it.

**Use it** for messages people write to each other, and for what a person and an assistant say.

**Use instead:**

- [`HyperListTile`](list-row.md) for a list of conversations.
- [`HyperTimeline`](timeline.md) for events that are not messages.
- [`HyperArrivingText`](arriving-text.md) for words that are still being written.

## How it is made

`HyperChatBubble(…)`

- `required HyperChatSide side`: Whether the message was received or sent.
- `required String text`: The text of the message.
- `HyperChatRunPosition position = HyperChatRunPosition.single`: The message's place among several from one sender: single, first, middle or last.
- `String? sender`: The sender's name, above their first message.
- `DateTime? time`: When it was sent, under the last message.
- `HyperChatStatus? status`: Whether your message is being sent, has arrived, was read or has failed.
- `VoidCallback? onRetry`: Called when someone presses Try again on a failed message.
- `bool? alwaysUse24HourFormat`: Whether to use the 24-hour format. Null follows the device.

## Its pieces

`HyperIcon(icon, …)`

- `HyperIconData icon`: The icon.
- `double? size`: Its size; the `IconTheme`'s when null.
- `Color? color`: Its colour; the `IconTheme`'s when null.
- `double? weight`: How thick its lines are, in the units of its box; 1.75 when null, and finer where a part shows it large.
- `String? semanticLabel`: What a screen reader hears.
- `bool? applyTextScaling`: Whether it grows with the reader's text size; the `IconTheme`'s when null (in Hyper's own theme, it does).

Used with it: [`HyperButton`](button.md), [`HyperIconButton`](icon-button.md).

## Read a conversation

Ana sends two messages, then you reply twice. Your first reply was read; the second was not sent and offers Try again. Long press or right click a message to open its menu: Copy, Reply, Delete, and Try again for the one that failed.

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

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
          HyperChatBubble(
            side: HyperChatSide.incoming,
            text: 'Are we still on for tonight?',
            position: HyperChatRunPosition.first,
            sender: 'Ana',
            time: DateTime(2026, 11, 12, 18, 1),
          ),
          HyperChatBubble(
            side: HyperChatSide.incoming,
            text: 'I booked the table for six.',
            position: HyperChatRunPosition.last,
            sender: 'Ana',
            time: DateTime(2026, 11, 12, 18, 2),
          ),
          const SizedBox(height: 8),
          HyperChatBubble(
            side: HyperChatSide.outgoing,
            text: 'Yes, see you at six',
            position: HyperChatRunPosition.first,
            time: DateTime(2026, 11, 12, 18, 4),
            status: HyperChatStatus.read,
          ),
          HyperChatBubble(
            side: HyperChatSide.outgoing,
            text: "I'll bring the tickets",
            position: HyperChatRunPosition.last,
            time: DateTime(2026, 11, 12, 18, 5),
            status: sent ? HyperChatStatus.sent : HyperChatStatus.failed,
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
import 'package:hyper_design_ui/hyper_design_ui.dart';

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
          HyperChatBubble(
            side: HyperChatSide.outgoing,
            text: 'Which train do I take on Friday?',
            time: DateTime(2026, 11, 12, 18, 1),
          ),
          const SizedBox(height: 8),
          HyperChatBubble(
            side: HyperChatSide.incoming,
            text: _answers[shown % _answers.length],
            sender: 'Assistant',
            time: DateTime(2026, 11, 12, 18, 2),
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              HyperIconButton.plain(
                icon: const HyperIcon(HyperIcons.chevronStart),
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
              HyperIconButton.plain(
                icon: const HyperIcon(HyperIcons.chevronEnd),
                semanticLabel: 'Next answer',
                onPressed: shown == count - 1
                    ? null
                    : () => setState(() => shown++),
              ),
              HyperButton.text(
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

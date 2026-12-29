# Chat bubble: `Fluent2MessageBubble`

A chat bubble holds one message of a conversation, on the side of the person who sent it.

**Use it** for messages people write to each other, and for what a person and an assistant say.

**Use instead:**

- [`Fluent2ListItem`](list-row.md) for a list of conversations.
- [`Fluent2Timeline`](timeline.md) for events that are not messages.
- [`Fluent2ArrivingText`](arriving-text.md) for words that are still being written.

## How it is made

`Fluent2MessageBubble(…)`

- `required RawChatSide side`: Whose message: incoming at the start, outgoing (yours) at the end; mirrored right to left.
- `required String text`: The words.
- `Widget? child`: What the message holds, in `text`'s place (a photo); `text` still names it for a screen reader.
- `RawChatRunPosition position = RawChatRunPosition.single`: Where it stands in a run from one sender, from RawChatMessage.runPositionsOf: a run's messages sit close together.
- `String? sender`: Who sent an incoming message, over the first of a run.
- `DateTime? time`: When it was sent, under the last of a run, in the reader's clock.
- `RawChatStatus? status`: For yours: sending, sent, delivered, read or failed, drawn in words.
- `VoidCallback? onRetry`: Called by Try again on a message that failed.

## Its pieces

`Fluent2ButtonAppearance`: `secondary`, `primary`, `outline`, `subtle`, `transparent`

`Fluent2ContextMenu(…)`

- `required List<RawMenuEntry> entries`: The rows, in order; `RawMenuEntry.divider` rules between groups.
- `required Widget child`: What the menu is for.
- `String? semanticLabel`: What a screen reader calls the menu.

Used with it: [`Fluent2Button`](button.md), [`Fluent2IconButton`](icon-button.md).

## Read a conversation

Ana sends two messages, then you reply twice. Your first reply was read; the second was not sent and offers Try again. Long press or right click a message to open its menu: Copy, Reply, Delete, and Try again for the one that failed.

```dart
import 'package:flutter/services.dart';
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

typedef _Message = ({
  int id,
  String? sender,
  String text,
  DateTime time,
  RawChatStatus? status,
});

class ReadConversation extends StatefulWidget {
  const ReadConversation({super.key});

  @override
  State<ReadConversation> createState() => _ReadConversationState();
}

class _ReadConversationState extends State<ReadConversation> {
  var _thread = <_Message>[
    (
      id: 1,
      sender: 'Ana',
      text: 'Are we still on for tonight?',
      time: DateTime(2026, 12, 10, 17, 58),
      status: null,
    ),
    (
      id: 2,
      sender: 'Ana',
      text: 'I can bring the tent.',
      time: DateTime(2026, 12, 10, 17, 59),
      status: null,
    ),
    (
      id: 3,
      sender: null,
      text: 'Yes! See you at six.',
      time: DateTime(2026, 12, 10, 18, 2),
      status: RawChatStatus.read,
    ),
    (
      id: 4,
      sender: null,
      text: "I'll bring the snacks.",
      time: DateTime(2026, 12, 10, 18, 3),
      status: RawChatStatus.failed,
    ),
  ];

  void _retry(_Message message) => setState(
    () => _thread = [
      for (final m in _thread)
        m.id == message.id
            ? (
                id: m.id,
                sender: m.sender,
                text: m.text,
                time: m.time,
                status: RawChatStatus.sent,
              )
            : m,
    ],
  );

  void _delete(_Message message) => setState(
    () => _thread = [
      for (final m in _thread)
        if (m.id != message.id) m,
    ],
  );

  @override
  Widget build(BuildContext context) {
    final positions = RawChatMessage.runPositionsOf(
      _thread,
      senderOf: (m) => m.sender,
      timeOf: (m) => m.time,
    );
    return SingleChildScrollView(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, message) in _thread.indexed)
              Fluent2ContextMenu(
                key: ValueKey(message.id),
                entries: [
                  RawMenuEntry(
                    label: 'Copy',
                    onPressed: () =>
                        Clipboard.setData(ClipboardData(text: message.text)),
                  ),
                  RawMenuEntry(label: 'Reply', onPressed: () {}),
                  if (message.status == RawChatStatus.failed)
                    RawMenuEntry(
                      label: 'Try again',
                      onPressed: () => _retry(message),
                    ),
                  RawMenuEntry(
                    label: 'Delete',
                    onPressed: () => _delete(message),
                    isDestructiveAction: true,
                  ),
                ],
                child: Fluent2MessageBubble(
                  side: message.sender == null
                      ? RawChatSide.outgoing
                      : RawChatSide.incoming,
                  text: message.text,
                  position: positions[i],
                  sender: message.sender,
                  time: message.time,
                  status: message.status,
                  onRetry: message.status == RawChatStatus.failed
                      ? () => _retry(message)
                      : null,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
```

## Compare answers

An answer from an assistant keeps its earlier versions. Try again adds one and shows it, and the arrows under the message go between them. Your app decides what a version is; the row is a few buttons and a text.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
          Fluent2MessageBubble(
            side: RawChatSide.outgoing,
            text: 'Which train do I take on Friday?',
            time: DateTime(2026, 11, 12, 18, 1),
          ),
          const SizedBox(height: 8),
          Fluent2MessageBubble(
            side: RawChatSide.incoming,
            text: _answers[shown % _answers.length],
            sender: 'Assistant',
            time: DateTime(2026, 11, 12, 18, 2),
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Fluent2IconButton(
                const Icon(Fluent2Icons.chevronLeft),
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
              Fluent2IconButton(
                const Icon(Fluent2Icons.chevronRight),
                semanticLabel: 'Next answer',
                onPressed: shown == count - 1
                    ? null
                    : () => setState(() => shown++),
              ),
              Fluent2Button(
                appearance: Fluent2ButtonAppearance.subtle,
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

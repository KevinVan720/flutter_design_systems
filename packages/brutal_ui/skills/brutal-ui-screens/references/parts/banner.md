# Banner: `BrutalNotice`

A banner is a message in the page that stays while it matters.

**Use it** for something that changes what people do next, such as being offline.

**Use instead:**

- [`showBrutalToast`](toast.md) to say that something is done.
- [`BrutalStateView`](status-view.md) for a part of the page that could not be shown.
- [`BrutalTag`](tag.md) for the state of one item.

## How it is made

`BrutalNotice(…)`

- `required Widget title`: Heading that names the condition.
- `Widget? message`: Explanation of what the connection change means.
- `BrutalNoticeTone tone = BrutalNoticeTone.info`: Chooses the notice’s visual emphasis.
- `Widget? icon`: A glyph in place of the tone's own.
- `List<Widget> actions = const []`: What can be done about it, after the text.
- `bool? live`: Whether it is announced as it appears; null announces a warning and a danger notice.

## Its pieces

`BrutalNoticeTone`: `info`, `success`, `warning`, `danger`

Used with it: [`BrutalButton`](button.md).

## Show a connection change

Choose Go offline. Read what will happen to your changes, then reconnect to clear the message.

```dart
import 'package:brutal_ui/brutal_ui.dart';

class ShowConnectionStatus extends StatefulWidget {
  const ShowConnectionStatus({super.key});
  @override
  State<ShowConnectionStatus> createState() => _ShowConnectionStatusState();
}

class _ShowConnectionStatusState extends State<ShowConnectionStatus> {
  bool offline = false;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (offline) ...[
          const BrutalNotice(
            title: Text('Sync paused'),
            message: Text('Edits will sync when you reconnect.'),
          ),
          const SizedBox(height: 12),
        ],
        BrutalButton(
          child: Text(offline ? 'Reconnect' : 'Go offline'),
          onPressed: () => setState(() => offline = !offline),
        ),
      ],
    ),
  );
}
```

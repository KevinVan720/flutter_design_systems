# Banner: `MinimalBanner`

A banner is a message in the page that stays while it matters.

**Use it** for something that changes what people do next, such as being offline.

**Use instead:**

- [`showMinimalSnackBar`](toast.md) to say that something is done.
- [`MinimalStatusView`](status-view.md) for a part of the page that could not be shown.
- [`MinimalTag`](tag.md) for the state of one item.

## How it is made

`MinimalBanner(…)`

- `required Widget title`: Heading that names the condition.
- `Widget? message`: Explanation of what the connection change means.
- `MinimalTone tone = MinimalTone.neutral`: Chooses the notice’s visual emphasis.
- `Widget? icon`: The glyph at its start; null takes the tone's own.
- `List<Widget> actions = const []`: At most two small buttons under the text.
- `VoidCallback? onDismissed`: Handles the notice’s dismiss action.

## Its pieces

`MinimalTone`: `neutral`, `primary`, `success`, `warning`, `destructive`

Used with it: [`MinimalButton`](button.md).

## Show a connection change

Choose Go offline. Read what will happen to your changes, then reconnect to clear the message.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
          const MinimalBanner(
            title: Text('Sync paused'),
            message: Text('Edits will sync when you reconnect.'),
          ),
          const SizedBox(height: 12),
        ],
        MinimalButton(
          child: Text(offline ? 'Reconnect' : 'Go offline'),
          onPressed: () => setState(() => offline = !offline),
        ),
      ],
    ),
  );
}
```

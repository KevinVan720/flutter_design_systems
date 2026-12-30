# Banner: `StudioBanner`

A banner is a message in the page that stays while it matters.

**Use it** for something that changes what people do next, such as being offline.

**Use instead:**

- [`showStudioToast`](toast.md) to say that something is done.
- [`StudioStatusView`](status-view.md) for a part of the page that could not be shown.
- [`StudioTag`](tag.md) for the state of one item.

## How it is made

`StudioBanner(…)`

- `required Widget message`: Explanation of what the connection change means.
- `Widget? title`: Heading that names the condition.
- `Widget? actionLabel`: The label of the action's button.
- `VoidCallback? onAction`: Called when the action's button is pressed.
- `VoidCallback? onClose`: Handles the notice’s close action.
- `bool danger = false`: Whether it is a warning, with a red light.
- `String? closeLabel`: The name of the button to close, for a screen reader; null says "Close" in the user's language.

Used with it: [`StudioButton`](button.md).

## Show a connection change

Choose Go offline. Read what will happen to your changes, then reconnect to clear the message.

```dart
import 'package:studio_ui/studio_ui.dart';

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
          const StudioBanner(
            title: Text('Sync paused'),
            message: Text('Edits will sync when you reconnect.'),
          ),
          const SizedBox(height: 12),
        ],
        StudioButton(
          Text(offline ? 'Reconnect' : 'Go offline'),
          onPressed: () => setState(() => offline = !offline),
        ),
      ],
    ),
  );
}
```

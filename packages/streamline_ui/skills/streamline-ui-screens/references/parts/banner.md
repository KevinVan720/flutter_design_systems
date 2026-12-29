# Banner: `StreamlineBanner`

A banner is a message in the page that stays while it matters.

**Use it** for something that changes what people do next, such as being offline.

**Use instead:**

- [`showStreamlineToast`](toast.md) to say that something is done.
- [`StreamlineStatusView`](status-view.md) for a part of the page that could not be shown.
- [`StreamlineTag`](tag.md) for the state of one item.

## How it is made

`StreamlineBanner(…)`

- `required Widget message`: What the banner says.
- `Widget? title`: A heading over the message.
- `StreamlineTone tone = StreamlineTone.info`: The lamp at its start: its glass and the sign on its lens (info, success, warning or danger). A danger banner is announced as it shows.
- `Widget? icon`: A sign on the lens in place of the tone's own.
- `List<Widget> actions = const []`: Keys under the message.
- `VoidCallback? onDismiss`: Shows a close key; called when it is pressed.

## Its pieces

`StreamlineTone`: `neutral`, `info`, `success`, `warning`, `danger`

Used with it: [`StreamlineButton`](button.md).

## Show a connection change

Choose Go offline. Read what will happen to your changes, then reconnect to clear the message.

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
          const StreamlineBanner(
            tone: StreamlineTone.warning,
            title: Text('Sync paused'),
            message: Text('Edits will sync when you reconnect.'),
          ),
          const SizedBox(height: 12),
        ],
        StreamlineButton(
          onPressed: () => setState(() => offline = !offline),
          child: Text(offline ? 'Reconnect' : 'Go offline'),
        ),
      ],
    ),
  );
}
```

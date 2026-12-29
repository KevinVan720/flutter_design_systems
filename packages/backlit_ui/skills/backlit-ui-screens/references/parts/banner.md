# Banner: `BacklitBanner`

A banner is a message in the page that stays while it matters.

**Use it** for something that changes what people do next, such as being offline.

**Use instead:**

- [`showBacklitToast`](toast.md) to say that something is done.
- [`BacklitStatusView`](status-view.md) for a part of the page that could not be shown.
- [`BacklitTag`](tag.md) for the state of one item.

## How it is made

`BacklitBanner(…)`

- `required Widget message`: What the banner says.
- `Widget? title`: A heading over the message.
- `BacklitTone tone = BacklitTone.neutral`: What it tells: neutral, success, warning or danger; the icon takes its colour, and danger is a red line.
- `Widget? icon`: An icon in place of the tone's own.
- `List<Widget> actions = const []`: Buttons under the message.
- `VoidCallback? onDismiss`: Shows a close button; called when it is pressed.

## Its pieces

`BacklitTone`: `neutral`, `success`, `warning`, `danger`

Used with it: [`BacklitButton`](button.md).

## Show a connection change

Choose Go offline. Read what will happen to your changes, then reconnect to clear the message.

```dart
import 'package:backlit_ui/backlit_ui.dart';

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
          const BacklitBanner(
            tone: BacklitTone.warning,
            title: Text('Sync paused'),
            message: Text('Edits will sync when you reconnect.'),
          ),
          const SizedBox(height: 12),
        ],
        BacklitButton(
          onPressed: () => setState(() => offline = !offline),
          child: Text(offline ? 'Reconnect' : 'Go offline'),
        ),
      ],
    ),
  );
}
```

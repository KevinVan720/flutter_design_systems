# Banner: `CyberdeckBanner`

A banner is a message in the page that stays while it matters.

**Use it** for something that changes what people do next, such as being offline.

**Use instead:**

- [`showCyberdeckToast`](toast.md) to say that something is done.
- [`CyberdeckStatusView`](status-view.md) for a part of the page that could not be shown.
- [`CyberdeckTag`](tag.md) for the state of one item.

## How it is made

`CyberdeckBanner(…)`

- `required Widget message`: Body text explaining the status.
- `Widget? title`: Short heading above `message`.
- `CyberdeckTagTone tone = CyberdeckTagTone.info`: Semantic status tone.
- `Widget? action`: Optional inline action control.
- `VoidCallback? onDismiss`: Called when the close button is pressed; null omits the button.

## Its pieces

`CyberdeckTagTone`: `neutral`, `info`, `success`, `warning`, `danger`, `fill`

Used with it: [`CyberdeckButton`](button.md).

## Show a connection change

Choose Go offline. Read what will happen to your changes, then reconnect to clear the message.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
          const CyberdeckBanner(
            title: Text('Sync paused'),
            message: Text('Edits will sync when you reconnect.'),
          ),
          const SizedBox(height: 12),
        ],
        CyberdeckButton(
          onPressed: () => setState(() => offline = !offline),
          child: Text(offline ? 'Reconnect' : 'Go offline'),
        ),
      ],
    ),
  );
}
```

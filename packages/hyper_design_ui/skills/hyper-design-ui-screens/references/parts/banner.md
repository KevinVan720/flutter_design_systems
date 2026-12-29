# Banner: `HyperBanner`

A banner is a message in the page that stays while it matters.

**Use it** for something that changes what people do next, such as being offline.

**Use instead:**

- [`showHyperToast`](toast.md) to say that something is done.
- [`HyperStatusView`](status-view.md) for a part of the page that could not be shown.
- [`HyperTag`](tag.md) for the state of one item.

## How it is made

`HyperBanner(…)`

- `required Widget message`: The text of the banner.
- `Widget? title`: A heading above the text.
- `HyperTone tone = HyperTone.neutral`: The kind of message: neutral, success, warning or danger. It sets the icon and its colour, and the ground is tinted with it.
- `Widget? icon`: An icon to show instead of the tone's own.
- `List<Widget> actions = const []`: Buttons under the text.
- `VoidCallback? onDismiss`: Called when the close button is pressed. Null hides the button.

## Its pieces

`HyperTone`: `neutral`, `accent`, `success`, `warning`, `danger`

Used with it: [`HyperButton`](button.md).

## Show a connection change

Choose Go offline. Read what will happen to your changes, then reconnect to clear the message.

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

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
          const HyperBanner(
            tone: HyperTone.warning,
            title: Text('Sync paused'),
            message: Text('Edits will sync when you reconnect.'),
          ),
          const SizedBox(height: 12),
        ],
        HyperButton(
          onPressed: () => setState(() => offline = !offline),
          child: Text(offline ? 'Reconnect' : 'Go offline'),
        ),
      ],
    ),
  );
}
```

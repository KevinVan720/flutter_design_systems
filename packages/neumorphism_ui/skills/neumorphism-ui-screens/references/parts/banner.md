# Banner: `NeumorphicBanner`

A banner is a message in the page that stays while it matters.

**Use it** for something that changes what people do next, such as being offline.

**Use instead:**

- [`showNeumorphicSnackBar`](toast.md) to say that something is done.
- [`NeumorphicStatusView`](status-view.md) for a part of the page that could not be shown.
- [`NeumorphicTag`](tag.md) for the state of one item.

## How it is made

`NeumorphicBanner(…)`

- `required Widget message`: Explanation of what the connection change means.
- `Widget? title`: Heading that names the condition.
- `NeumorphicTone tone = NeumorphicTone.info`: Chooses the notice’s visual emphasis.
- `Widget? mark`: Custom status mark; the message still carries its meaning.
- `Widget? action`: An optional action displayed with the notice.
- `VoidCallback? onDismiss`: Handles the notice’s dismiss action.
- `String? dismissLabel`: The accessible label for dismissal; null uses localizations.
- `bool live = false`: Whether to emphasize the active state with the pigment colour.

## Its pieces

`NeumorphicTone`: `info`, `success`, `warning`, `danger`

Used with it: [`NeumorphicButton`](button.md).

## Show a connection change

Choose Go offline. Read what will happen to your changes, then reconnect to clear the message.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
          const NeumorphicBanner(
            message: Text('Edits will sync when you reconnect.'),
            title: Text('Sync paused'),
          ),
          const SizedBox(height: 12),
        ],
        NeumorphicButton(
          child: Text(offline ? 'Reconnect' : 'Go offline'),
          onPressed: () => setState(() => offline = !offline),
        ),
      ],
    ),
  );
}
```

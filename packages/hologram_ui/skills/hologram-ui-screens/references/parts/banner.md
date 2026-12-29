# Banner: `HologramBanner`

A banner is a message in the page that stays while it matters.

**Use it** for something that changes what people do next, such as being offline.

**Use instead:**

- [`showHologramToast`](toast.md) to say that something is done.
- [`HologramStatusView`](status-view.md) for a part of the page that could not be shown.
- [`HologramChip`](tag.md) for the state of one item.

## How it is made

`HologramBanner(…)`

- `required Widget message`: Its words.
- `Widget? title`: A line over the words.
- `HologramTone tone = HologramTone.info`: What it is about: info, success, warning or danger.
- `Widget? icon`: Its glyph; the tone's when null.
- `List<Widget> actions = const []`: Buttons at its end, under the words when the banner is narrow.
- `VoidCallback? onDismiss`: Shows a close key that calls this.

## Its pieces

`HologramTone`: `info`, `success`, `warning`, `danger`

Used with it: [`HologramButton`](button.md).

## Show a connection change

Choose Go offline. Read what will happen to your changes, then reconnect to clear the message.

```dart
import 'package:hologram_ui/hologram_ui.dart';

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
          const HologramBanner(
            tone: HologramTone.warning,
            title: Text('Sync paused'),
            message: Text('Edits will sync when you reconnect.'),
          ),
          const SizedBox(height: 12),
        ],
        HologramButton(
          onPressed: () => setState(() => offline = !offline),
          child: Text(offline ? 'Reconnect' : 'Go offline'),
        ),
      ],
    ),
  );
}
```

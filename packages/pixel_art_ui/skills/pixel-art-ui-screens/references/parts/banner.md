# Banner: `PixelBanner`

A banner is a message in the page that stays while it matters.

**Use it** for something that changes what people do next, such as being offline.

**Use instead:**

- [`showPixelToast`](toast.md) to say that something is done.
- [`PixelStatusView`](status-view.md) for a part of the page that could not be shown.
- [`PixelBadge`](tag.md) for the state of one item.

## How it is made

`PixelBanner(…)`

- `required Widget message`: The text.
- `Widget? title`: The title.
- `PixelTone tone = PixelTone.info`: What it means, which gives it its colour and its icon.
- `PixelIconData? icon`: The icon; the tone's when null.
- `List<Widget> actions = const []`: Buttons at the end, or below the text when there is little space.
- `VoidCallback? onDismiss`: Called when its close button is pressed; null shows no button.

## Its pieces

`PixelTone`: `info`, `success`, `warning`, `danger`

Used with it: [`PixelButton`](button.md), [`PixelGapY`](page.md), [`PixelIconData`](drawn-in-pixels.md).

## Show a connection change

Choose Go offline. Read what will happen to your changes, then reconnect to clear the message.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
          const PixelBanner(
            tone: PixelTone.warning,
            title: Text('Sync paused'),
            message: Text('Edits will sync when you reconnect.'),
          ),
          const PixelGapY(6),
        ],
        PixelButton(
          onPressed: () => setState(() => offline = !offline),
          child: Text(offline ? 'Reconnect' : 'Go offline'),
        ),
      ],
    ),
  );
}
```

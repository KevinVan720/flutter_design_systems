# Banner: `PixelBanner`

A banner is a message in the page that stays while it matters.

**Use it** for something that changes what people do next, such as being offline.

**Use instead:**

- [`showPixelToast`](toast.md) to say that something is done.
- [`PixelStatusView`](status-view.md) for a part of the page that could not be shown.
- [`PixelBadge`](tag.md) for the state of one item.

## How it is made

`PixelBanner(…)`

- `required Widget message`: The text under it.
- `Widget? title`: Its headline.
- `PixelTone tone = PixelTone.info`: What kind of news it is: info, success, warning or danger.
- `PixelIconData? icon`: A glyph in place of the tone's own.
- `List<Widget> actions = const []`: Keys under the message.
- `VoidCallback? onDismiss`: Shows a close key and is called on its press.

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

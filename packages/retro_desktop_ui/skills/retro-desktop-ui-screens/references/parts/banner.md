# Banner: `RetroDesktopBanner`

A banner is a message in the page that stays while it matters.

**Use it** for something that changes what people do next, such as being offline.

**Use instead:**

- [`showRetroDesktopSnackBar`](toast.md) to say that something is done.
- [`RetroDesktopStatusView`](status-view.md) for a part of the page that could not be shown.
- [`RetroDesktopTag`](tag.md) for the state of one item.

## How it is made

`RetroDesktopBanner(…)`

- `required Widget title`: Heading that names the condition.
- `Widget? message`: Explanation of what the connection change means.
- `RetroDesktopTone tone = RetroDesktopTone.info`: Chooses the notice’s visual emphasis.
- `List<Widget> actions = const []`: The actions displayed after the content.
- `VoidCallback? onDismissed`: Handles the notice’s dismiss action.
- `String? dismissLabel`: Overrides the accessible name of the dismiss action.
- `bool live = true`: Whether changes are announced as a live region.
- `Widget? mark`: An identifying glyph or caller-supplied widget.

## Its pieces

`RetroDesktopTone`: `info`, `success`, `warning`, `danger`

Used with it: [`RetroDesktopButton`](button.md), [`RetroDesktopSurface`](page.md).

## Show a connection change

Choose Go offline. Read what will happen to your changes, then reconnect to clear the message.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopSurface(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (offline) ...[
            const RetroDesktopBanner(
              title: Text('Sync paused'),
              message: Text('Edits will sync when you reconnect.'),
            ),
            const SizedBox(height: 12),
          ],
          RetroDesktopButton(
            Text(offline ? 'Reconnect' : 'Go offline'),
            onPressed: () => setState(() => offline = !offline),
          ),
        ],
      ),
    ),
  );
}
```

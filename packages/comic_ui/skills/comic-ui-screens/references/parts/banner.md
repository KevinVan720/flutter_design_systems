# Banner: `ComicBanner`

A banner is a message in the page that stays while it matters.

**Use it** for something that changes what people do next, such as being offline.

**Use instead:**

- [`showComicSnackBar`](toast.md) to say that something is done.
- [`ComicStatusView`](status-view.md) for a part of the page that could not be shown.
- [`ComicTag`](tag.md) for the state of one item.

## How it is made

`ComicBanner(message, …)`

- `Widget message`: Explanation of what the connection change means.
- `Widget? title`: Heading that names the condition.
- `ComicTone tone = ComicTone.info`: Chooses the notice’s visual emphasis.
- `Widget? action`: A button to act on it.
- `VoidCallback? onDismiss`: Handles the notice’s dismiss action.
- `String? dismissLabel`: The close button's name for a screen reader; "Dismiss" in the app's language when null.
- `bool live = false`: Whether a screen reader reads it when it appears or changes.
- `Widget? leading`: Something in place of the icon.

## Its pieces

`ComicTone`: `info`, `success`, `warning`, `danger`

Used with it: [`ComicButton`](button.md).

## Show a connection change

Choose Go offline. Read what will happen to your changes, then reconnect to clear the message.

```dart
import 'package:comic_ui/comic_ui.dart';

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
          const ComicBanner(
            Text('Edits will sync when you reconnect.'),
            title: Text('Sync paused'),
          ),
          const SizedBox(height: 12),
        ],
        ComicButton(
          child: Text(offline ? 'Reconnect' : 'Go offline'),
          onPressed: () => setState(() => offline = !offline),
        ),
      ],
    ),
  );
}
```

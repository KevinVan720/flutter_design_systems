# Banner: `CivicNotificationBanner`

A banner is a message in the page that stays while it matters.

**Use it** for something that changes what people do next, such as being offline.

**Use instead:**

- [`CivicToast.show`](toast.md) to say that something is done.
- [`CivicEmptyState`](status-view.md) for a part of the page that could not be shown.
- [`CivicTag`](tag.md) for the state of one item.

## How it is made

`CivicNotificationBanner(…)`

- `required Widget title`: The title, such as "Important" or "Success".
- `required Widget child`: The message.
- `CivicTone tone = CivicTone.info`: The kind of message, which sets the colour.
- `bool? announce`: Whether a screen reader says it when it appears; when null, only for a success or an error.

## Its pieces

`CivicTone`: `neutral`, `info`, `success`, `warning`, `error`

Used with it: [`CivicButton`](button.md).

## Show a connection change

Choose Go offline. Read what will happen to your changes, then reconnect to clear the message.

```dart
import 'package:civic_ui/civic_ui.dart';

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
          const CivicNotificationBanner(
            title: Text('Sync paused'),
            child: Text('Edits will sync when you reconnect.'),
          ),
          const SizedBox(height: 12),
        ],
        CivicButton(
          child: Text(offline ? 'Reconnect' : 'Go offline'),
          onPressed: () => setState(() => offline = !offline),
        ),
      ],
    ),
  );
}
```

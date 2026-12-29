# Banner: `CivicNotificationBanner`

A banner is a message in the page that stays while it matters.

**Use it** for something that changes what people do next, such as being offline.

**Use instead:**

- [`CivicToast.show`](toast.md) to say that something is done.
- [`CivicEmptyState`](status-view.md) for a part of the page that could not be shown.
- [`CivicTag`](tag.md) for the state of one item.

## How it is made

`CivicNotificationBanner(…)`

- `required Widget title`: Heading that names the condition.
- `required Widget child`: Explanation of what the connection change means.
- `CivicTone tone = CivicTone.info`: Chooses the notice’s visual emphasis.
- `bool? announce`: Whether a screen reader hears it as it appears; null: a success and an error are heard, the others are not.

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

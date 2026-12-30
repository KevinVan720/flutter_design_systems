# Banner: `KeycapBanner`

A banner is a message in the page that stays while it matters.

**Use it** for something that changes what people do next, such as being offline.

**Use instead:**

- [`showKeycapToast`](toast.md) to say that something is done.
- [`KeycapStatusView`](status-view.md) for a part of the page that could not be shown.
- [`KeycapTag`](tag.md) for the state of one item.

## How it is made

`KeycapBanner(…)`

- `required Widget title`: The title, usually a `Text`.
- `Widget? message`: A text below the title.
- `KeycapTone tone = KeycapTone.info`: What the message means, which decides its icon and its colour.
- `List<Widget> actions = const []`: Buttons below the text, or beside it in a window of 600 or wider, usually `KeycapButton.text`.
- `VoidCallback? onDismissed`: Called when the close button is pressed; null shows no such button.

## Its pieces

`KeycapTone`: `info`, `success`, `warning`, `danger`

Used with it: [`KeycapButton`](button.md).

## Show a connection change

Choose Go offline. Read what will happen to your changes, then reconnect to clear the message.

```dart
import 'package:keycap_ui/keycap_ui.dart';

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
          const KeycapBanner(
            title: Text('Sync paused'),
            message: Text('Edits will sync when you reconnect.'),
          ),
          const SizedBox(height: 12),
        ],
        KeycapButton(
          onPressed: () => setState(() => offline = !offline),
          child: Text(offline ? 'Reconnect' : 'Go offline'),
        ),
      ],
    ),
  );
}
```

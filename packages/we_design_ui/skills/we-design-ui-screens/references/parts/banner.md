# Banner: `WeBanner`

A banner is a message in the page that stays while it matters.

**Use it** for something that changes what people do next, such as being offline.

**Use instead:**

- [`showWeToast`](toast.md) to say that something is done.
- [`WeStatusView`](status-view.md) for a part of the page that could not be shown.
- [`WeTag`](tag.md) for the state of one item.

## How it is made

`WeBanner(…)`

- `required Widget message`: The message.
- `Widget? title`: The title.
- `WeTone tone = WeTone.neutral`: The kind, which sets the icon and the colours.
- `bool strong = false`: Whether the background has the full colour, for something urgent.
- `Widget? icon`: The icon, instead of that of the `tone`.
- `List<Widget> actions = const []`: The buttons below the text.
- `VoidCallback? onDismiss`: Called when its close button is pressed; null shows no button.

## Its pieces

`WeTone`: `neutral`, `info`, `success`, `warning`, `danger`

Used with it: [`WeButton`](button.md).

## Show a connection change

Choose Go offline. Read what will happen to your changes, then reconnect to clear the message.

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
          const WeBanner(
            tone: WeTone.warning,
            title: Text('Sync paused'),
            message: Text('Edits will sync when you reconnect.'),
          ),
          const SizedBox(height: 12),
        ],
        WeButton(
          onPressed: () => setState(() => offline = !offline),
          child: Text(offline ? 'Reconnect' : 'Go offline'),
        ),
      ],
    ),
  );
}
```

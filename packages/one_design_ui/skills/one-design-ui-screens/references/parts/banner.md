# Banner: `OneBanner`

A banner is a message in the page that stays while it matters.

**Use it** for something that changes what people do next, such as being offline.

**Use instead:**

- [`showOneToast`](toast.md) to say that something is done.
- [`OneStatusView`](status-view.md) for a part of the page that could not be shown.
- [`OneTag`](tag.md) for the state of one item.

## How it is made

`OneBanner(…)`

- `required Widget message`: The message.
- `Widget? title`: The title above it.
- `OneTone tone = OneTone.neutral`: What kind of message it is.
- `Widget? icon`: An icon in place of that of the `tone`.
- `List<Widget> actions = const []`: Buttons below the text.
- `VoidCallback? onDismiss`: Called by the close button; null shows none.

## Its pieces

`OneTone`: `neutral`, `accent`, `success`, `warning`, `danger`

Used with it: [`OneButton`](button.md).

## Show a connection change

Choose Go offline. Read what will happen to your changes, then reconnect to clear the message.

```dart
import 'package:one_design_ui/one_design_ui.dart';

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
          const OneBanner(
            tone: OneTone.warning,
            title: Text('Sync paused'),
            message: Text('Edits will sync when you reconnect.'),
          ),
          const SizedBox(height: 12),
        ],
        OneButton(
          onPressed: () => setState(() => offline = !offline),
          child: Text(offline ? 'Reconnect' : 'Go offline'),
        ),
      ],
    ),
  );
}
```

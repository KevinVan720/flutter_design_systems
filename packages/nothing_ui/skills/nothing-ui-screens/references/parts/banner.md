# Banner: `NothingBanner`

A banner is a message in the page that stays while it matters.

**Use it** for something that changes what people do next, such as being offline.

**Use instead:**

- [`showNothingToast`](toast.md) to say that something is done.
- [`NothingStatusView`](status-view.md) for a part of the page that could not be shown.
- [`NothingTag`](tag.md) for the state of one item.

## How it is made

`NothingBanner(…)`

- `required Widget message`: The message.
- `Widget? title`: The title above it.
- `NothingTone tone = NothingTone.neutral`: What kind of message it is.
- `Widget? icon`: An icon in place of that of the `tone`.
- `List<Widget> actions = const []`: Buttons below the text.
- `VoidCallback? onDismiss`: Called by the close button; null shows none.

## Its pieces

`NothingTone`: `neutral`, `success`, `warning`, `danger`

Used with it: [`NothingButton`](button.md).

## Show a connection change

Choose Go offline. Read what will happen to your changes, then reconnect to clear the message.

```dart
import 'package:nothing_ui/nothing_ui.dart';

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
          const NothingBanner(
            tone: NothingTone.warning,
            title: Text('Sync paused'),
            message: Text('Edits will sync when you reconnect.'),
          ),
          const SizedBox(height: 12),
        ],
        NothingButton(
          onPressed: () => setState(() => offline = !offline),
          child: Text(offline ? 'Reconnect' : 'Go offline'),
        ),
      ],
    ),
  );
}
```

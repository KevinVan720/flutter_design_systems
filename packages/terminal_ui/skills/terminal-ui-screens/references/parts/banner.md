# Banner: `TermBanner`

A banner is a message in the page that stays while it matters.

**Use it** for something that changes what people do next, such as being offline.

**Use instead:**

- [`showTermToast`](toast.md) to say that something is done.
- [`TermStatusView`](status-view.md) for a part of the page that could not be shown.
- [`TermTag`](tag.md) for the state of one item.

## How it is made

`TermBanner(…)`

- `required Widget message`: Explanation of what the connection change means.
- `TermTone tone = TermTone.info`: Chooses the notice’s visual emphasis.
- `Widget? title`: Heading that names the condition.
- `Widget? action`: Optional control beside the notice.

## Its pieces

`TermTone`: `neutral`, `info`, `success`, `warning`, `error`

Used with it: [`TermButton`](button.md).

## Show a connection change

Choose Go offline. Read what will happen to your changes, then reconnect to clear the message.

```dart
import 'package:terminal_ui/terminal_ui.dart';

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
          const TermBanner(
            title: Text('Sync paused'),
            message: Text('Edits will sync when you reconnect.'),
          ),
          const SizedBox(height: 12),
        ],
        TermButton(
          label: Text(offline ? 'Reconnect' : 'Go offline'),
          onPressed: () => setState(() => offline = !offline),
        ),
      ],
    ),
  );
}
```

# Banner: `WeBanner`

A banner is a message in the page that stays while it matters.

**Use it** for something that changes what people do next, such as being offline.

**Use instead:**

- [`showWeToast`](toast.md) to say that something is done.
- [`WeStatusView`](status-view.md) for a part of the page that could not be shown.
- [`WeTag`](tag.md) for the state of one item.

## How it is made

`WeBanner(…)`

- `required Widget message`: What it says.
- `Widget? title`: Its heading.
- `WeTone tone = WeTone.neutral`: What it says about its words: its icon and the icon's colour.
- `bool strong = false`: Whether the tone fills the whole banner, with white words: for what stops the reader.
- `Widget? icon`: An icon in place of the tone's.
- `List<Widget> actions = const []`: Buttons under the words.
- `VoidCallback? onDismiss`: Closes it: a button at its end when given.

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

# Banner: `LacquerBanner`

A banner is a message in the page that stays while it matters.

**Use it** for something that changes what people do next, such as being offline.

**Use instead:**

- [`showLacquerToast`](toast.md) to say that something is done.
- [`LacquerStatusView`](status-view.md) for a part of the page that could not be shown.
- [`LacquerTag`](tag.md) for the state of one item.

## How it is made

`LacquerBanner(…)`

- `required Widget title`: What it says first.
- `Widget? message`: More text under it.
- `LacquerTone tone = LacquerTone.info`: Its tone.
- `Widget? icon`: Its icon; null: the tone's own.
- `List<Widget> actions = const []`: Buttons at its foot (text buttons).
- `bool live = false`: Whether a screen reader says it as it arrives.

## Its pieces

`LacquerTone`: `neutral`, `info`, `success`, `warning`, `danger`

Used with it: [`LacquerButton`](button.md).

## Show a connection change

Choose Go offline. Read what will happen to your changes, then reconnect to clear the message.

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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
          const LacquerBanner(
            title: Text('Sync paused'),
            message: Text('Edits will sync when you reconnect.'),
          ),
          const SizedBox(height: 12),
        ],
        LacquerButton(
          onPressed: () => setState(() => offline = !offline),
          child: Text(offline ? 'Reconnect' : 'Go offline'),
        ),
      ],
    ),
  );
}
```

# Banner: `ExpressiveBanner`

A banner is a message in the page that stays while it matters.

**Use it** for something that changes what people do next, such as being offline.

**Use instead:**

- [`showExpressiveSnackBar`](toast.md) to say that something is done.
- [`ExpressiveStatusView`](status-view.md) for a part of the page that could not be shown.
- [`ExpressiveTag`](tag.md) for the state of one item.

## How it is made

`ExpressiveBanner(…)`

- `required Widget message`: Explanation of what the connection change means.
- `Widget? title`: Heading that names the condition.
- `Widget? icon`: A leading glyph (one of `ExpressiveSymbols`), or none.
- `List<ExpressiveBannerAction> actions = const <ExpressiveBannerAction>[]`: Its actions, as text buttons along the bottom edge: `primary` on a neutral banner, the tone's content colour on a toned one.
- `ExpressiveTone tone = ExpressiveTone.neutral`: Chooses the notice’s visual emphasis.

## Its pieces

`ExpressiveBannerAction(label, …)`

- `Widget label`: The button's label.
- `required VoidCallback? onPressed`: What a tap does.

`ExpressiveTone`: `neutral`, `primary`, `error`, `success`, `warning`

Used with it: [`ExpressiveFilledButton`](button.md).

## Show a connection change

Choose Go offline. Read what will happen to your changes, then reconnect to clear the message.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
          const ExpressiveBanner(
            title: Text('Sync paused'),
            message: Text('Edits will sync when you reconnect.'),
          ),
          const SizedBox(height: 12),
        ],
        ExpressiveFilledButton(
          child: Text(offline ? 'Reconnect' : 'Go offline'),
          onPressed: () => setState(() => offline = !offline),
        ),
      ],
    ),
  );
}
```

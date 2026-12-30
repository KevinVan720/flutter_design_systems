# Banner: `SketchBanner`

A banner is a message in the page that stays while it matters.

**Use it** for something that changes what people do next, such as being offline.

**Use instead:**

- [`showSketchToast`](toast.md) to say that something is done.
- [`SketchStatusView`](status-view.md) for a part of the page that could not be shown.
- [`SketchTag`](tag.md) for the state of one item.

## How it is made

`SketchBanner(…)`

- `required Widget title`: The title, usually a `Text`.
- `Widget? message`: A text below the title.
- `SketchTone tone = SketchTone.info`: What the message means, which decides its colour and icon.
- `Widget? icon`: The icon; null uses the one of `tone`.
- `List<Widget> actions = const []`: Buttons below the text.
- `bool live = false`: Whether a screen reader reads it as soon as it appears.

## Its pieces

`SketchTone`: `neutral`, `info`, `success`, `warning`, `danger`

Used with it: [`SketchButton`](button.md).

## Show a connection change

Choose Go offline. Read what will happen to your changes, then reconnect to clear the message.

```dart
import 'package:sketch_ui/sketch_ui.dart';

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
          const SketchBanner(
            title: Text('Sync paused'),
            message: Text('Edits will sync when you reconnect.'),
          ),
          const SizedBox(height: 12),
        ],
        SketchButton(
          onPressed: () => setState(() => offline = !offline),
          child: Text(offline ? 'Reconnect' : 'Go offline'),
        ),
      ],
    ),
  );
}
```

# Banner: `AntAlert`

A banner is a message in the page that stays while it matters.

**Use it** for something that changes what people do next, such as being offline.

**Use instead:**

- [`showAntMessage`](toast.md) to say that something is done.
- [`AntResult`](status-view.md) for a part of the page that could not be shown.
- [`AntTag`](tag.md) for the state of one item.

## How it is made

`AntAlert(…)`

- `required Widget title`: What it says.
- `Widget? description`: More about it, under the `title`.
- `AntStatus status = AntStatus.processing`: What its colour and its sign say; `AntStatus.processing` is only something to know, blue.
- `bool showIcon = true`: Whether a sign stands before it.
- `Widget? icon`: A sign of its own, in place of the status's.
- `bool banner = false`: Whether it goes from edge to edge at the top of a page, without a line and without corners.
- `Widget? action`: What stands at its end: a small button.
- `VoidCallback? onClose`: Called by a cross at its end; no cross when null.

## Its pieces

`AntStatus`: `neutral`, `processing`, `success`, `warning`, `error`

Used with it: [`AntButton`](icon-button.md).

## Show a connection change

Choose Go offline. Read what will happen to your changes, then reconnect to clear the message.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
          const AntAlert(
            status: AntStatus.warning,
            title: Text('Sync paused'),
            description: Text('Edits will sync when you reconnect.'),
          ),
          const SizedBox(height: 12),
        ],
        AntButton(
          onPressed: () => setState(() => offline = !offline),
          child: Text(offline ? 'Reconnect' : 'Go offline'),
        ),
      ],
    ),
  );
}
```

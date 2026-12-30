# Banner: `SpectrumInlineAlert`

A banner is a message in the page that stays while it matters.

**Use it** for something that changes what people do next, such as being offline.

**Use instead:**

- [`showSpectrumToast`](toast.md) to say that something is done.
- [`SpectrumIllustratedMessage`](status-view.md) for a part of the page that could not be shown.
- [`SpectrumBadge`](tag.md) for the state of one item.

## How it is made

`SpectrumInlineAlert(…)`

- `required Widget message`: The message.
- `Widget? title`: A title above the message.
- `SpectrumTone tone = SpectrumTone.neutral`: The kind of message, which sets the colour and the icon.
- `SpectrumAlertFill fillStyle = SpectrumAlertFill.border`: How it shows its colour.
- `Widget? icon`: An icon instead of the one of its `tone`.
- `List<Widget> actions = const []`: Buttons under the message.
- `VoidCallback? onDismiss`: Called when the close button is pressed; null shows no button.

## Its pieces

`SpectrumAlertFill`: `border`, `subtle`, `bold`

`SpectrumTone`: `neutral`, `informative`, `positive`, `notice`, `negative`

Used with it: [`SpectrumButton`](button.md).

## Show a connection change

Choose Go offline. Read what will happen to your changes, then reconnect to clear the message.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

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
          const SpectrumInlineAlert(
            tone: SpectrumTone.notice,
            title: Text('Sync paused'),
            message: Text('Edits will sync when you reconnect.'),
          ),
          const SizedBox(height: 12),
        ],
        SpectrumButton(
          onPressed: () => setState(() => offline = !offline),
          child: Text(offline ? 'Reconnect' : 'Go offline'),
        ),
      ],
    ),
  );
}
```

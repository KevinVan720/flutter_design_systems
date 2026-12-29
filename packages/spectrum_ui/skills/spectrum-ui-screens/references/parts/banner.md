# Banner: `SpectrumInlineAlert`

A banner is a message in the page that stays while it matters.

**Use it** for something that changes what people do next, such as being offline.

**Use instead:**

- [`showSpectrumToast`](toast.md) to say that something is done.
- [`SpectrumIllustratedMessage`](status-view.md) for a part of the page that could not be shown.
- [`SpectrumBadge`](tag.md) for the state of one item.

## How it is made

`SpectrumInlineAlert(…)`

- `required Widget message`: The text of the banner.
- `Widget? title`: A heading above the text.
- `SpectrumTone tone = SpectrumTone.neutral`: What kind of message it is: neutral, informative, positive, notice or negative. It sets the icon and the colour.
- `SpectrumAlertFill fillStyle = SpectrumAlertFill.border`: With a line round it, pale, or filled.
- `Widget? icon`: An icon to show instead of the tone's own.
- `List<Widget> actions = const []`: Buttons under the text.
- `VoidCallback? onDismiss`: Called when the close button is pressed. Null hides the button.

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

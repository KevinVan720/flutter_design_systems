# Banner: `PolariscopeBanner`

A banner is a message in the page that stays while it matters.

**Use it** for something that changes what people do next, such as being offline.

**Use instead:**

- [`showPolariscopeToast`](toast.md) to say that something is done.
- [`PolariscopeStatusView`](status-view.md) for a part of the page that could not be shown.
- [`PolariscopeTag`](tag.md) for the state of one item.

## How it is made

`PolariscopeBanner(…)`

- `required Widget message`: What the banner says.
- `Widget? title`: A heading over the message.
- `PolariscopeTone tone = PolariscopeTone.info`: The glyph's ink: info, success, warning or danger.
- `Widget? icon`: A glyph in place of the tone's own.
- `List<Widget> actions = const []`: Keys under the message.
- `VoidCallback? onDismiss`: Shows a close key; called when it is pressed.

## Its pieces

`PolariscopeTone`: `neutral`, `info`, `success`, `warning`, `danger`

Used with it: [`PolariscopeButton`](button.md).

## Show a connection change

Choose Go offline. Read what will happen to your changes, then reconnect to clear the message.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
          const PolariscopeBanner(
            tone: PolariscopeTone.warning,
            title: Text('Sync paused'),
            message: Text('Edits will sync when you reconnect.'),
          ),
          const SizedBox(height: 12),
        ],
        PolariscopeButton(
          onPressed: () => setState(() => offline = !offline),
          child: Text(offline ? 'Reconnect' : 'Go offline'),
        ),
      ],
    ),
  );
}
```

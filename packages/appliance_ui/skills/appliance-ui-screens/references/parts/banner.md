# Banner: `ApplianceBanner`

A banner is a message in the page that stays while it matters.

**Use it** for something that changes what people do next, such as being offline.

**Use instead:**

- [`showApplianceToast`](toast.md) to say that something is done.
- [`ApplianceStatusView`](status-view.md) for a part of the page that could not be shown.
- [`ApplianceTag`](tag.md) for the state of one item.

## How it is made

`ApplianceBanner(…)`

- `required Widget title`: Heading that names the condition.
- `Widget? message`: Explanation of what the connection change means.
- `ApplianceBannerTone tone = ApplianceBannerTone.info`: Chooses the notice’s visual emphasis.
- `Widget? action`: A button to act on it.
- `VoidCallback? onClose`: Handles the notice’s close action.
- `String? closeLabel`: The name of the close button for a screen reader; null says "Close" in the user's language.

## Its pieces

`ApplianceBannerTone`: `info`, `ready`, `danger`

Used with it: [`ApplianceButton`](button.md).

## Show a connection change

Choose Go offline. Read what will happen to your changes, then reconnect to clear the message.

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
          const ApplianceBanner(
            title: Text('Sync paused'),
            message: Text('Edits will sync when you reconnect.'),
          ),
          const SizedBox(height: 12),
        ],
        ApplianceButton(
          child: Text(offline ? 'Reconnect' : 'Go offline'),
          onPressed: () => setState(() => offline = !offline),
        ),
      ],
    ),
  );
}
```

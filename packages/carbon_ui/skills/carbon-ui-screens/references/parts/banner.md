# Banner: `CarbonBanner`

A banner is a message in the page that stays while it matters.

**Use it** for something that changes what people do next, such as being offline.

**Use instead:**

- [`showCarbonToast`](toast.md) to say that something is done.
- [`CarbonStatusView`](status-view.md) for a part of the page that could not be shown.
- [`CarbonTag`](tag.md) for the state of one item.

## How it is made

`CarbonBanner(…)`

- `required Widget title`: The title, usually a `Text`.
- `Widget? message`: The text after the title.
- `CarbonTone tone = CarbonTone.info`: What it means, which gives it its colour and its icon.
- `Widget? icon`: The icon; null uses the one of `tone`.
- `List<Widget> actions = const []`: Buttons at its end, or below the text in a narrow window.
- `bool lowContrast = false`: Whether it has a light tint of its `tone`.
- `VoidCallback? onClose`: Called by the close button; null for a banner without one.
- `bool live = false`: Whether a screen reader reads it as soon as it appears.

## Its pieces

`CarbonTone`: `neutral`, `info`, `success`, `warning`, `danger`

Used with it: [`CarbonButton`](button.md).

## Show a connection change

Choose Go offline. Read what will happen to your changes, then reconnect to clear the message.

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
          const CarbonBanner(
            title: Text('Sync paused'),
            message: Text('Edits will sync when you reconnect.'),
          ),
          const SizedBox(height: 12),
        ],
        CarbonButton(
          onPressed: () => setState(() => offline = !offline),
          child: Text(offline ? 'Reconnect' : 'Go offline'),
        ),
      ],
    ),
  );
}
```

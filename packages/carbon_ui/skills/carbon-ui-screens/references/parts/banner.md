# Banner: `CarbonBanner`

A banner is a message in the page that stays while it matters.

**Use it** for something that changes what people do next, such as being offline.

**Use instead:**

- [`showCarbonToast`](toast.md) to say that something is done.
- [`CarbonStatusView`](status-view.md) for a part of the page that could not be shown.
- [`CarbonTag`](tag.md) for the state of one item.

## How it is made

`CarbonBanner(…)`

- `required Widget title`: What it says first, in `heading-compact-01` (a `Text` takes it).
- `Widget? message`: Carbon's subtitle, beside the title in `body-compact-01`.
- `CarbonTone tone = CarbonTone.info`: Its kind: info, success, warning or danger (Carbon's error); neutral is Carbon's `info-square`.
- `Widget? icon`: Its icon; null: Carbon's status icon for `tone`.
- `List<Widget> actions = const []`: Keys at its end (Carbon's actionable notification).
- `bool lowContrast = false`: Carbon's `lowContrast`.
- `VoidCallback? onClose`: Called by the close key; null: no close key (`hideCloseButton`).
- `bool live = false`: Whether a screen reader says it as it arrives.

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

# Status view: `OneStatusView`

A status view says what happened to a part of the page and what people can do about it.

**Use it** in place of content that could not be shown, with a way to try again.

**Use instead:**

- [`OneBanner`](banner.md) when the rest can still be used.
- [`OneWorkMark`](work-mark.md) for one piece of work among others.

## How it is made

`OneStatusView(…)`

- `required Widget title`: What happened, in a few words.
- `Widget? message`: What to do next.
- `OneIconData? icon`: The icon above the title. By default it follows the tone.
- `OneTone tone = OneTone.neutral`: The kind of message: neutral, success, warning or danger. It sets the icon and its colour.
- `List<Widget> actions = const []`: Buttons under the message.
- `bool compact = false`: Whether to use a smaller icon and title, for a small panel.

## Its pieces

`OneIconData(path, …)`

- `String path`: The SVG path data.
- `Size box = const Size(24, 24)`: The box the path lies in.
- `bool directional = false`: Whether it points along the reading direction, and is mirrored from right to left.
- `bool filled = false`: Whether it is a shape and not lines.

`OneTone`: `neutral`, `accent`, `success`, `warning`, `danger`

Used with it: [`OneButton`](button.md).

## Retry a file list

The file list could not load. Retry to see the recovered item, then reset the example to return to the error.

```dart
import 'package:one_design_ui/one_design_ui.dart';

class RetryFileList extends StatefulWidget {
  const RetryFileList({super.key});
  @override
  State<RetryFileList> createState() => _RetryFileListState();
}

class _RetryFileListState extends State<RetryFileList> {
  bool failed = true;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 380),
    child: failed
        ? OneStatusView(
            tone: OneTone.danger,
            title: const Text('Files unavailable'),
            message: const Text('The connection was interrupted.'),
            actions: [
              OneButton(
                onPressed: () => setState(() => failed = false),
                child: const Text('Retry'),
              ),
            ],
          )
        : Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Planning notes'),
              const SizedBox(height: 12),
              OneButton(
                onPressed: () => setState(() => failed = true),
                child: const Text('Reset example'),
              ),
            ],
          ),
  );
}
```

# Status view: `BacklitStatusView`

A status view says what happened to a part of the page and what people can do about it.

**Use it** in place of content that could not be shown, with a way to try again.

**Use instead:**

- [`BacklitBanner`](banner.md) when the rest can still be used.
- [`BacklitWorkMark`](work-mark.md) for one piece of work among others.

## How it is made

`BacklitStatusView(…)`

- `required Widget title`: What happened, in a few words.
- `Widget? message`: What to do about it.
- `BacklitIconData? icon`: An icon in the round mark; null: the tone's own.
- `BacklitTone tone = BacklitTone.neutral`: What it tells: neutral, success, warning or danger; the icon takes its colour, and danger is a red line.
- `List<Widget> actions = const []`: Buttons under the message.
- `bool compact = false`: A smaller mark and heading, for a panel.

## Its pieces

`BacklitIconData(path, …)`

- `String path`: The SVG path data.
- `bool directional = false`: Whether it points along the reading direction, and is mirrored from right to left.
- `bool filled = false`: Whether what the lines enclose is filled.

`BacklitTone`: `neutral`, `success`, `warning`, `danger`

Used with it: [`BacklitButton`](button.md).

## Retry a file list

The file list could not load. Retry to see the recovered item, then reset the example to return to the error.

```dart
import 'package:backlit_ui/backlit_ui.dart';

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
        ? BacklitStatusView(
            tone: BacklitTone.danger,
            title: const Text('Files unavailable'),
            message: const Text('The connection was interrupted.'),
            actions: [
              BacklitButton(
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
              BacklitButton(
                onPressed: () => setState(() => failed = true),
                child: const Text('Reset example'),
              ),
            ],
          ),
  );
}
```

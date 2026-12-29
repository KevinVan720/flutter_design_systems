# Status view: `WeStatusView`

A status view says what happened to a part of the page and what people can do about it.

**Use it** in place of content that could not be shown, with a way to try again.

**Use instead:**

- [`WeBanner`](banner.md) when the rest can still be used.
- [`WeTaskMark`](work-mark.md) for one piece of work among others.

## How it is made

`WeStatusView(…)`

- `required Widget title`: What happened, in a few words. A screen reader hears it as a heading.
- `Widget? message`: More about it.
- `WeIconData? icon`: The icon over it; the `tone`'s own when null, none for a neutral one.
- `Widget? picture`: A picture in place of the icon.
- `WeTone tone = WeTone.neutral`: What it says has happened.
- `List<Widget> actions = const []`: What can be done, the main one first.
- `bool compact = false`: Whether it stands in a small place: a card, a list.

## Its pieces

`WeIconData(path, …)`

- `String path`: The SVG path data.
- `bool directional = false`: Whether it points along the reading direction, and is mirrored from right to left.

`WeIconData.lines(…)`: The SVG path data `path`, drawn as lines as thin as those of WeUI's outlined icons.

`WeTone`: `neutral`, `info`, `success`, `warning`, `danger`

Used with it: [`WeButton`](button.md).

## Retry a file list

The file list could not load. Retry to see the recovered item, then reset the example to return to the error.

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
    child: SingleChildScrollView(
      child: failed
          ? WeStatusView(
              tone: WeTone.danger,
              title: const Text('Files unavailable'),
              message: const Text('The connection was interrupted.'),
              actions: [
                WeButton(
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
                WeButton(
                  onPressed: () => setState(() => failed = true),
                  child: const Text('Reset example'),
                ),
              ],
            ),
    ),
  );
}
```

# Status view: `PixelStatusView`

A status view says what happened to a part of the page and what people can do about it.

**Use it** in place of content that could not be shown, with a way to try again.

**Use instead:**

- [`PixelBanner`](banner.md) when the rest can still be used.
- [`PixelWorkMark`](work-mark.md) for one piece of work among others.

## How it is made

`PixelStatusView(…)`

- `required Widget title`: Its headline.
- `Widget? message`: More text.
- `PixelIconData? icon`: A glyph in place of the tone's own.
- `PixelTone? tone`: What it shows: info, success, warning or danger; none for a plain state.
- `List<Widget> actions = const []`: What to do about it: keys.
- `bool compact = false`: Whether it sits in a row, for a narrow slot.

## Its pieces

`PixelTone`: `info`, `success`, `warning`, `danger`

Used with it: [`PixelButton`](button.md), [`PixelGapY`](page.md), [`PixelIconData`](drawn-in-pixels.md).

## Retry a file list

The file list could not load. Retry to see the recovered item, then reset the example to return to the error.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
        ? PixelStatusView(
            tone: PixelTone.danger,
            title: const Text('Files unavailable'),
            message: const Text('The connection was interrupted.'),
            actions: [
              PixelButton(
                onPressed: () => setState(() => failed = false),
                child: const Text('Retry'),
              ),
            ],
          )
        : Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Planning notes'),
              const PixelGapY(6),
              PixelButton(
                onPressed: () => setState(() => failed = true),
                child: const Text('Reset example'),
              ),
            ],
          ),
  );
}
```

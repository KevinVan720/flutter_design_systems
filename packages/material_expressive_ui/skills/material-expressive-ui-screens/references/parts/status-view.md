# Status view: `ExpressiveStatusView`

A status view says what happened to a part of the page and what people can do about it.

**Use it** in place of content that could not be shown, with a way to try again.

**Use instead:**

- [`ExpressiveEmptyState`](empty-state.md) for a list with nothing in it yet.
- [`ExpressiveBanner`](banner.md) when the rest can still be used.
- [`ExpressiveWorkMark`](work-mark.md) for one piece of work among others.

## How it is made

`ExpressiveStatusView.loading(…)`

- `Widget? message`: Explains the failure.

`ExpressiveStatusView.error(…)`: Failed: `title`, why in `message`, and a retry when `onRetry` is set. Also takes `required Widget title`, `VoidCallback? onRetry`, `Widget? retryLabel`, `Widget? icon = const ExpressiveGlyph(RawGlyph.error)`.

`ExpressiveStatusView.success(…)`: Done: `title`, what follows in `message`, and the next step when `actionLabel` and `onAction` are set. Also takes `required Widget title`, `Widget? actionLabel`, `VoidCallback? onAction`, `Widget icon = const ExpressiveGlyph(RawGlyph.check)`.

Used with it: [`ExpressiveFilledButton`](button.md).

## Retry a file list

The file list could not load. Retry to see the recovered item, then reset the example to return to the error.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

class RetryFileList extends StatefulWidget {
  const RetryFileList({super.key});
  @override
  State<RetryFileList> createState() => _RetryFileListState();
}

class _RetryFileListState extends State<RetryFileList> {
  bool failed = true;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 380),
      child: failed
          ? ExpressiveStatusView.error(
              title: Text('Files unavailable'),
              message: Text('The connection was interrupted.'),
              onRetry: () => setState(() => failed = false),
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Planning notes'),
                const SizedBox(height: 12),
                ExpressiveFilledButton(
                  child: Text('Reset example'),
                  onPressed: () => setState(() => failed = true),
                ),
              ],
            ),
    ),
  );
}
```

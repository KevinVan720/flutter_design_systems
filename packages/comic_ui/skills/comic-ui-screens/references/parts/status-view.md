# Status view: `ComicStatusView`

A status view says what happened to a part of the page and what people can do about it.

**Use it** in place of content that could not be shown, with a way to try again.

**Use instead:**

- [`ComicEmptyState`](empty-state.md) for a list with nothing in it yet.
- [`ComicBanner`](banner.md) when the rest can still be used.
- [`ComicWorkMark`](work-mark.md) for one piece of work among others.

## How it is made

`ComicStatusView.loading(…)`

- `String? semanticLabel`: What is loading, for a screen reader.

`ComicStatusView.empty(…)`: When there is nothing to show yet. Also takes `required Widget title`, `Widget? message`, `Widget? action`. Without `semanticLabel`.

`ComicStatusView.error(…)`: When it failed; `onRetry` offers another try. Also takes `required Widget title`, `Widget? message`, `VoidCallback? onRetry`, `Widget? action`. Without `semanticLabel`.

`ComicStatusView.success(…)`: When it is done. Also takes `required Widget title`, `required Widget message`, `Widget? action`. Without `semanticLabel`.

Used with it: [`ComicButton`](button.md).

## Retry a file list

The file list could not load. Retry to see the recovered item, then reset the example to return to the error.

```dart
import 'package:comic_ui/comic_ui.dart';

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
          ? ComicStatusView.error(
              title: Text('Files unavailable'),
              message: Text('The connection was interrupted.'),
              onRetry: () => setState(() => failed = false),
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Planning notes'),
                const SizedBox(height: 12),
                ComicButton(
                  child: Text('Reset example'),
                  onPressed: () => setState(() => failed = true),
                ),
              ],
            ),
    ),
  );
}
```

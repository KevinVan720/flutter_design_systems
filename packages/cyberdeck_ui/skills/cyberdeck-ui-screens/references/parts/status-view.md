# Status view: `CyberdeckStatusView`

A status view says what happened to a part of the page and what people can do about it.

**Use it** in place of content that could not be shown, with a way to try again.

**Use instead:**

- [`CyberdeckEmptyState`](empty-state.md) for a list with nothing in it yet.
- [`CyberdeckBanner`](banner.md) when the rest can still be used.
- [`CyberdeckWorkMark`](work-mark.md) for one piece of work among others.

## How it is made

`CyberdeckStatusView(…)`

- `required CyberdeckStatusKind kind`: Status variant controlling icon/spinner and accent colour.
- `required Widget title`: Headline summarizing the state.
- `Widget? message`: Optional detail line.
- `Widget? action`: Optional recovery or next-step action.

## Its pieces

`CyberdeckStatusKind`: `loading`, `error`, `success`, `empty`

Used with it: [`CyberdeckButton`](button.md).

## Retry a file list

The file list could not load. Retry to see the recovered item, then reset the example to return to the error.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
        ? CyberdeckStatusView(
            kind: CyberdeckStatusKind.error,
            title: Text('Files unavailable'),
            message: Text('The connection was interrupted.'),
            action: CyberdeckButton(
              onPressed: () => setState(() => failed = false),
              child: const Text('Retry'),
            ),
          )
        : Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Planning notes'),
              const SizedBox(height: 12),
              CyberdeckButton(
                onPressed: () => setState(() => failed = true),
                child: const Text('Reset example'),
              ),
            ],
          ),
  );
}
```

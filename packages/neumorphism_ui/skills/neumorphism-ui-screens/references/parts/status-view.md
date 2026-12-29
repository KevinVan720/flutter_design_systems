# Status view: `NeumorphicStatusView`

A status view says what happened to a part of the page and what people can do about it.

**Use it** in place of content that could not be shown, with a way to try again.

**Use instead:**

- [`NeumorphicEmptyState`](empty-state.md) for a list with nothing in it yet.
- [`NeumorphicBanner`](banner.md) when the rest can still be used.
- [`NeumorphicWorkMark`](work-mark.md) for one piece of work among others.

## How it is made

`NeumorphicStatusView(…)`

- `required NeumorphicStatusKind status`: Which status it shows.
- `Widget? title`: Heading that describes the failure.
- `Widget? message`: Explains the failure.
- `Widget? actionLabel`: The label on the recovery action.
- `VoidCallback? onAction`: Handles the retry action.

`NeumorphicStatusView.loading(…)`: The loading status: the mark, and `title` and `message` when given. Without `status`, `actionLabel`, `onAction`.

`NeumorphicStatusView.error(…)`: The failed status: `title`, `message`, and Try again (or `actionLabel`) calling `onAction`. Without `status`.

`NeumorphicStatusView.success(…)`: The done status: `title`, `message`, and `actionLabel` calling `onAction`. Without `status`.

## Its pieces

`NeumorphicStatusKind`: `loading`, `error`, `success`

Used with it: [`NeumorphicButton`](button.md).

## Retry a file list

The file list could not load. Retry to see the recovered item, then reset the example to return to the error.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
        ? NeumorphicStatusView.error(
            title: Text('Files unavailable'),
            message: Text('The connection was interrupted.'),
            onAction: () => setState(() => failed = false),
            actionLabel: Text('Retry'),
          )
        : Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Planning notes'),
              const SizedBox(height: 12),
              NeumorphicButton(
                child: Text('Reset example'),
                onPressed: () => setState(() => failed = true),
              ),
            ],
          ),
  );
}
```

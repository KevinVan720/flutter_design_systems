# Status view: `CarbonStatusView`

A status view says what happened to a part of the page and what people can do about it.

**Use it** in place of content that could not be shown, with a way to try again.

**Use instead:**

- [`CarbonBanner`](banner.md) when the rest can still be used.
- [`CarbonWorkMark`](work-mark.md) for one piece of work among others.

## How it is made

`CarbonStatusView(…)`

- `required CarbonStatus status`: What it says.
- `required Widget title`: Its title (a `Text` takes the title style).
- `Widget? message`: More text under it.
- `Widget? icon`: Its icon; null: the status's own (an `Icon` is redrawn with square caps).
- `List<Widget> actions = const []`: Buttons under it.

## Its pieces

`CarbonStatus`: `empty`, `error`, `offline`, `success`, `loading`

Used with it: [`CarbonButton`](button.md).

## Retry a file list

The file list could not load. Retry to see the recovered item, then reset the example to return to the error.

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
        ? CarbonStatusView(
            status: CarbonStatus.error,
            title: Text('Files unavailable'),
            message: Text('The connection was interrupted.'),
            actions: [
              CarbonButton(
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
              CarbonButton(
                onPressed: () => setState(() => failed = true),
                child: const Text('Reset example'),
              ),
            ],
          ),
  );
}
```

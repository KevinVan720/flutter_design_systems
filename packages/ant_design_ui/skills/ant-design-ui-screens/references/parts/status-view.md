# Status view: `AntResult`

A status view says what happened to a part of the page and what people can do about it.

**Use it** in place of content that could not be shown, with a way to try again.

**Use instead:**

- [`AntEmpty`](empty-state.md) for a list with nothing in it yet.
- [`AntAlert`](banner.md) when the rest can still be used.
- [`AntWorkMark`](work-mark.md) for one piece of work among others.

## How it is made

`AntResult(…)`

- `AntStatus status = AntStatus.processing`: How it ended; `AntStatus.processing` is only something to know, blue.
- `Widget? icon`: A sign or a picture of its own, in place of the status's.
- `required Widget title`: What happened.
- `Widget? subtitle`: More about it.
- `List<Widget> actions = const []`: Where to go from here: buttons.
- `Widget? child`: More, on a grey ground under it all.

## Its pieces

`AntButtonType`: `standard`, `primary`, `dashed`, `filled`, `text`, `link`

`AntStatus`: `neutral`, `processing`, `success`, `warning`, `error`

Used with it: [`AntButton`](icon-button.md).

## Retry a file list

The file list could not load. Retry to see the recovered item, then reset the example to return to the error.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
        ? AntResult(
            status: AntStatus.error,
            title: const Text('Files unavailable'),
            subtitle: const Text('The connection was interrupted.'),
            actions: [
              AntButton(
                type: AntButtonType.primary,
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
              AntButton(
                onPressed: () => setState(() => failed = true),
                child: const Text('Reset example'),
              ),
            ],
          ),
  );
}
```

# Status view: `ApplianceStatusView`

A status view says what happened to a part of the page and what people can do about it.

**Use it** in place of content that could not be shown, with a way to try again.

**Use instead:**

- [`ApplianceEmptyState`](empty-state.md) for a list with nothing in it yet.
- [`ApplianceBanner`](banner.md) when the rest can still be used.
- [`ApplianceWorkMark`](work-mark.md) for one piece of work among others.

## How it is made

`ApplianceStatusView(…)`

- `required ApplianceStatus status`: Chooses the error presentation.
- `required Widget title`: Heading that describes the failure.
- `Widget? message`: A text below the title, as what happened.
- `List<Widget> actions = const []`: Controls offered below the explanation.

## Its pieces

`ApplianceStatus`: `success`, `error`, `info`, `working`

Used with it: [`ApplianceButton`](button.md).

## Retry a file list

The file list could not load. Retry to see the recovered item, then reset the example to return to the error.

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
        ? ApplianceStatusView(
            status: ApplianceStatus.error,
            title: Text('Files unavailable'),
            message: Text('The connection was interrupted.'),
            actions: [
              ApplianceButton(
                child: Text('Retry'),
                onPressed: () => setState(() => failed = false),
              ),
            ],
          )
        : Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Planning notes'),
              const SizedBox(height: 12),
              ApplianceButton(
                child: Text('Reset example'),
                onPressed: () => setState(() => failed = true),
              ),
            ],
          ),
  );
}
```

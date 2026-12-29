# Status view: `PolariscopeStatusView`

A status view says what happened to a part of the page and what people can do about it.

**Use it** in place of content that could not be shown, with a way to try again.

**Use instead:**

- [`PolariscopeBanner`](banner.md) when the rest can still be used.
- [`PolariscopeWorkMark`](work-mark.md) for one piece of work among others.

## How it is made

`PolariscopeStatusView(…)`

- `required Widget title`: What happened, in a few words.
- `Widget? message`: What to do about it.
- `Widget? icon`: A glyph in the moulded disc; null: the tone's own.
- `PolariscopeTone? tone`: The ink of the glyph: info, success, warning or danger.
- `List<Widget> actions = const []`: Keys under the message.
- `bool compact = false`: A smaller disc and heading, for a panel.

## Its pieces

`PolariscopeTone`: `neutral`, `info`, `success`, `warning`, `danger`

Used with it: [`PolariscopeButton`](button.md).

## Retry a file list

The file list could not load. Retry to see the recovered item, then reset the example to return to the error.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
        ? PolariscopeStatusView(
            tone: PolariscopeTone.danger,
            title: const Text('Files unavailable'),
            message: const Text('The connection was interrupted.'),
            actions: [
              PolariscopeButton(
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
              PolariscopeButton(
                onPressed: () => setState(() => failed = true),
                child: const Text('Reset example'),
              ),
            ],
          ),
  );
}
```

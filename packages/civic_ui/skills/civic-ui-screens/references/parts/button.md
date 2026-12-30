# Button: `CivicButton`

A button runs an action on the current screen.

**Use it** for what people do here, named with a verb, such as Save a draft.

**Use instead:**

- [`CivicLink`](link.md) to take people to another page.
- [`CivicIconButton`](icon-button.md) where there is no room for words and everyone knows the symbol.
- [`CivicSplitButton`](split-button.md) for an action that comes in a few variants.

## How it is made

`CivicButton(…)`

- `required VoidCallback? onPressed`: Called when pressed; null disables it.
- `required Widget child`: The label.
- `bool isDestructiveAction = false`: Whether the action is destructive, such as deleting.
- `Widget? icon`: An icon after the label.
- `bool? expand`: Whether it fills the available width; when null, only in a window below 600 wide.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `WidgetStatesController? statesController`: The states it shows, such as `WidgetState.focused`; null creates a controller.
- `bool busy = false`: Whether its action is running.
- `String? busyLabel`: The label while `busy`; "Loading" in the app's language when null.

`CivicButton.label(…)`: The main action of a page, with a text as its label. Also takes `String label`. Without `child`.

`CivicButton.secondary(…)`: Another action, such as "Save and come back later".

`CivicButton.start(…)`: A larger button with an arrow that starts a service, such as "Start now". Without `isDestructiveAction`.

## Save a draft

Save the draft, then reset the example to try the action again.

```dart
import 'package:civic_ui/civic_ui.dart';

class SaveDraft extends StatefulWidget {
  const SaveDraft({super.key});
  @override
  State<SaveDraft> createState() => _SaveDraftState();
}

class _SaveDraftState extends State<SaveDraft> {
  bool saved = false;
  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.center,
    spacing: 12,
    runSpacing: 12,
    children: [
      CivicButton(
        expand: false,
        onPressed: saved ? null : () => setState(() => saved = true),
        child: Text(saved ? 'Draft saved' : 'Save draft'),
      ),
      CivicButton.secondary(
        expand: false,
        onPressed: saved ? () => setState(() => saved = false) : null,
        child: const Text('Reset'),
      ),
    ],
  );
}
```

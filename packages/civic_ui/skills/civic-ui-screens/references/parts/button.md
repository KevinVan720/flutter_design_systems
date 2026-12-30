# Button: `CivicButton`

A button runs an action on the current screen.

**Use it** for what people do here, named with a verb, such as Save a draft.

**Use instead:**

- [`CivicLink`](link.md) to take people to another page.
- [`CivicIconButton`](icon-button.md) where there is no room for words and everyone knows the symbol.
- [`CivicSplitButton`](split-button.md) for an action that comes in a few variants.

## How it is made

`CivicButton(…)`

- `required VoidCallback? onPressed`: Runs the action. Pass null to disable it.
- `required Widget child`: Widget that labels the action.
- `bool isDestructiveAction = false`: Uses the destructive treatment.
- `Widget? icon`: Places an icon after the label.
- `bool? expand`: Controls whether the button fills its row.
- `FocusNode? focusNode`: Supplies the FocusNode owned by the caller.
- `bool autofocus = false`: Requests keyboard focus when the control first appears.
- `WidgetStatesController? statesController`: Observes or updates the control’s widget states.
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

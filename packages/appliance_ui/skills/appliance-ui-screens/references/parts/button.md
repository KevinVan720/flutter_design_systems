# Button: `ApplianceButton`

A button runs an action on the current screen.

**Use it** for what people do here, named with a verb, such as Save a draft.

**Use instead:**

- [`ApplianceLink`](link.md) to take people to another page.
- [`ApplianceIconButton`](icon-button.md) where there is no room for words and everyone knows the symbol.
- [`ApplianceSplitButton`](split-button.md) for an action that comes in a few variants.

## How it is made

`ApplianceButton(…)`

- `required VoidCallback? onPressed`: Runs the action. Pass null to disable it.
- `required Widget child`: The widget shown on the control.
- `Widget? icon`: Adds an icon beside the legend.
- `bool isDestructiveAction = false`: Applies the destructive action treatment.
- `FocusNode? focusNode`: Supplies the FocusNode owned by the caller.
- `bool autofocus = false`: Requests keyboard focus when the control first appears.

`ApplianceButton.filled(…)`: A button for the main action of a page, in the accent colour.

`ApplianceButton.text(…)`: A button without a surface, for less important actions, with its label in the accent colour.

## Save a draft

Save the draft, then reset the example to try the action again.

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
      ApplianceButton.filled(
        onPressed: saved ? null : () => setState(() => saved = true),
        child: Text(saved ? 'Draft saved' : 'Save draft'),
      ),
      ApplianceButton(
        onPressed: saved ? () => setState(() => saved = false) : null,
        child: Text('Reset'),
      ),
    ],
  );
}
```

# Button: `LedgerButton`

A button runs an action on the current screen.

**Use it** for what people do here, named with a verb, such as Save a draft.

**Use instead:**

- [`LedgerMoreLink`](link.md) to take people to another page.
- [`LedgerIconButton`](icon-button.md) where there is no room for words and everyone knows the symbol.
- [`LedgerSplitButton`](split-button.md) for an action that comes in a few variants.

## How it is made

`LedgerButton(label, …)`

- `Widget label`: Action in the button’s own type.
- `required VoidCallback? onPressed`: Runs the action. Pass null to disable it.
- `Widget? icon`: Adds an icon to the component.
- `bool iconAfter = false`: Places the icon after its label.
- `bool expand = false`: Allows the control to fill the available width.
- `bool isDestructiveAction = false`: Applies the destructive action treatment.
- `LedgerButtonSize size = LedgerButtonSize.large`: Selects a button size.
- `String? semanticLabel`: Supplies an accessible name.
- `FocusNode? focusNode`: Supplies the FocusNode owned by the caller.
- `bool autofocus = false`: Requests keyboard focus when the control first appears.

`LedgerButton.filled(…)`: The page's one action, filled in the accent green.

`LedgerButton.ink(…)`: A firm action on a raised surface, filled with the text colour.

`LedgerButton.text(…)`: An action with no frame: its text alone, in the text colour.

## Its pieces

`LedgerButtonSize`: `small`, `medium`, `large`

## Save a draft

Save the draft, then reset the example to try the action again.

```dart
import 'package:ledger_ui/ledger_ui.dart';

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
      LedgerButton.filled(
        Text(saved ? 'Draft saved' : 'Save draft'),
        onPressed: saved ? null : () => setState(() => saved = true),
      ),
      LedgerButton(
        Text('Reset'),
        onPressed: saved ? () => setState(() => saved = false) : null,
      ),
    ],
  );
}
```

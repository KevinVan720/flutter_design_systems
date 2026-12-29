# Button: `TermButton`

A button runs an action on the current screen.

**Use it** for what people do here, named with a verb, such as Save a draft.

**Use instead:**

- [`TermLink`](link.md) to take people to another page.
- [`TermIconButton`](icon-button.md) where there is no room for words and everyone knows the symbol.
- [`TermSplitButton`](split-button.md) for an action that comes in a few variants.

## How it is made

`TermButton(…)`

- `required Widget label`: Text shown on the action.
- `VoidCallback? onPressed`: Runs the action. Pass null to disable it.
- `SingleActivator? shortcut`: Prints the keyboard hint beside the label.
- `bool isDestructiveAction = false`: Uses the destructive colour.
- `FocusNode? focusNode`: Its focus; one given is the caller's to dispose, and null makes and disposes its own.
- `bool autofocus = false`: Whether it takes focus when first shown.

`TermButton.filled(…)`: The screen's primary button: the cells between its brackets filled in the accent (or, destructive, the danger colour).

## Save a draft

Save the draft, then reset the example to try the action again.

```dart
import 'package:terminal_ui/terminal_ui.dart';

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
      TermButton.filled(
        label: Text(saved ? 'Draft saved' : 'Save draft'),
        onPressed: saved ? null : () => setState(() => saved = true),
      ),
      TermButton(
        label: Text('Reset'),
        onPressed: saved ? () => setState(() => saved = false) : null,
      ),
    ],
  );
}
```

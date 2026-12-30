# Button: `TermButton`

A button runs an action on the current screen.

**Use it** for what people do here, named with a verb, such as Save a draft.

**Use instead:**

- [`TermLink`](link.md) to take people to another page.
- [`TermIconButton`](icon-button.md) where there is no room for words and everyone knows the symbol.
- [`TermSplitButton`](split-button.md) for an action that comes in a few variants.

## How it is made

`TermButton(…)`

- `required Widget label`: Its label.
- `VoidCallback? onPressed`: Called when pressed; null disables it.
- `SingleActivator? shortcut`: A shortcut that is shown after the button.
- `bool isDestructiveAction = false`: Whether it deletes something: it is red.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

`TermButton.filled(…)`: A filled button, for the main action of a page.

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

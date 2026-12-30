# Button: `FrostedButton`

A button runs an action on the current screen.

**Use it** for what people do here, named with a verb, such as Save a draft.

**Use instead:**

- [`FrostedLink`](link.md) to take people to another page.
- [`FrostedIconButton`](icon-button.md) where there is no room for words and everyone knows the symbol.
- [`FrostedSplitButton`](split-button.md) for an action that comes in a few variants.

## How it is made

`FrostedButton(…)`

- `required Widget child`: The widget shown on the control.
- `required VoidCallback? onPressed`: Runs the action. Pass null to disable it.
- `Widget? icon`: Adds an icon beside the label.
- `bool expand = false`: Stretches the button across its available row.
- `String? semanticLabel`: Supplies an accessible name for the action.
- `FrostedButtonSize size = FrostedButtonSize.regular`: Selects the button size.
- `FocusNode? focusNode`
- `bool autofocus = false`

`FrostedButton.glass(…)`: A button of lesser importance, on glass, as "Cancel".

`FrostedButton.quiet(…)`: A button that is only text until the pointer is over it, it has the focus or it is pressed, as "Not now".

`FrostedButton.destructive(…)`: A button for something that can't be undone, as "Delete": red text on glass with a little red.

## Its pieces

`FrostedButtonSize`: `regular`, `small`

## Save a draft

Save the draft, then reset the example to try the action again.

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
      FrostedButton(
        onPressed: saved ? null : () => setState(() => saved = true),
        child: Text(saved ? 'Draft saved' : 'Save draft'),
      ),
      FrostedButton.glass(
        onPressed: saved ? () => setState(() => saved = false) : null,
        child: Text('Reset'),
      ),
    ],
  );
}
```

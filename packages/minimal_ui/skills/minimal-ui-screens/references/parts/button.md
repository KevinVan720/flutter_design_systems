# Button: `MinimalButton`

A button runs an action on the current screen.

**Use it** for what people do here, named with a verb, such as Save a draft.

**Use instead:**

- [`MinimalLink`](link.md) to take people to another page.
- [`MinimalIconButton`](icon-button.md) where there is no room for words and everyone knows the symbol.
- [`MinimalSplitButton`](split-button.md) for an action that comes in a few variants.

## How it is made

`MinimalButton(…)`

- `required Widget child`: The widget shown on the control.
- `VoidCallback? onPressed`: Runs the action. Pass null to disable it.
- `MinimalButtonVariant variant = MinimalButtonVariant.primary`: Primary, secondary, ghost or destructive.
- `MinimalButtonSize size = MinimalButtonSize.medium`: Selects the small, medium or large size.
- `Widget? icon`: Adds an icon to the component.
- `bool expand = false`: Allows the control to fill the available width.
- `bool busy = false`: Suppresses activation while the action is in progress.
- `FocusNode? focusNode`: Supplies the FocusNode owned by the caller.
- `bool autofocus = false`: Requests keyboard focus when the control first appears.

## Its pieces

`MinimalButtonSize`: `small`, `medium`, `large`

`MinimalButtonVariant`: `primary`, `secondary`, `ghost`, `destructive`

## Save a draft

Save the draft, then reset the example to try the action again.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
      MinimalButton(
        onPressed: saved ? null : () => setState(() => saved = true),
        child: Text(saved ? 'Draft saved' : 'Save draft'),
      ),
      MinimalButton(
        variant: MinimalButtonVariant.secondary,
        onPressed: saved ? () => setState(() => saved = false) : null,
        child: Text('Reset'),
      ),
    ],
  );
}
```

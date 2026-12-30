# Button: `OneButton`

A button runs an action on the current screen.

**Use it** for what people do here, named with a verb, such as Save a draft.

**Use instead:**

- [`OneLink`](link.md) to take people to another page.
- [`OneIconButton`](icon-button.md) where there is no room for words and everyone knows the symbol.
- [`OneSplitButton`](split-button.md) for an action that comes in a few variants.

## How it is made

`OneButton(…)`

- `required VoidCallback? onPressed`: Called when the button is pressed. Null disables it.
- `required Widget child`: The label, usually a `Text`.
- `VoidCallback? onLongPress`: Called when the button is held down.
- `Widget? icon`: An icon before the label, usually an `OneIcon`.
- `bool isDestructiveAction = false`: Whether the action deletes or ends something. The label turns red.
- `bool loading = false`: Whether the action is still running. Dots go round in the button, and presses are ignored.
- `OneButtonSize size = OneButtonSize.medium`: How large it is.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `String? semanticLabel`: What a screen reader reads instead of the text.
- `WidgetStatesController? statesController`: Its states, to read or to set.

`OneButton.primary(…)`: The main action, in the accent.

`OneButton.text(…)`: Words alone, with a face under a pointer, a press or the keyboard.

## Its pieces

`OneButtonSize`: `large`, `medium`, `small`

## Save a draft

Save the draft, then reset the example to try the action again.

```dart
import 'package:one_design_ui/one_design_ui.dart';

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
      OneButton.primary(
        onPressed: saved ? null : () => setState(() => saved = true),
        child: Text(saved ? 'Draft saved' : 'Save draft'),
      ),
      OneButton(
        onPressed: saved ? () => setState(() => saved = false) : null,
        child: const Text('Reset'),
      ),
    ],
  );
}
```

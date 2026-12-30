# Button: `NothingButton`

A button runs an action on the current screen.

**Use it** for what people do here, named with a verb, such as Save a draft.

**Use instead:**

- [`NothingLink`](link.md) to take people to another page.
- [`NothingIconButton`](icon-button.md) where there is no room for words and everyone knows the symbol.
- [`NothingSplitButton`](split-button.md) for an action that comes in a few variants.

## How it is made

`NothingButton(…)`

- `required VoidCallback? onPressed`: Called when the button is pressed. Null disables it.
- `required Widget child`: The label, usually a `Text`.
- `VoidCallback? onLongPress`: Called when the button is held down.
- `Widget? icon`: An icon before the label, usually a `NothingIcon`.
- `bool isDestructiveAction = false`: Whether the action deletes or ends something. The label turns red.
- `bool loading = false`: Whether the action is still running. Dots take the label's place, and presses are ignored.
- `bool expand = false`: Whether the button fills the width, a little taller, for buttons under each other in a dialog.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `String? semanticLabel`: What a screen reader reads instead of the label.
- `WidgetStatesController? statesController`: Its states, to read or to set.

`NothingButton.primary(…)`: The main button of a page, which is filled.

`NothingButton.accent(…)`: A button in the accent colour, for the one thing that matters most.

`NothingButton.soft(…)`: A grey button without an outline, for a dialog with buttons below each other.

`NothingButton.text(…)`: A button without a background until it is used.

## Save a draft

Save the draft, then reset the example to try the action again.

```dart
import 'package:nothing_ui/nothing_ui.dart';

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
      NothingButton.primary(
        onPressed: saved ? null : () => setState(() => saved = true),
        child: Text(saved ? 'Draft saved' : 'Save draft'),
      ),
      NothingButton(
        onPressed: saved ? () => setState(() => saved = false) : null,
        child: const Text('Reset'),
      ),
    ],
  );
}
```

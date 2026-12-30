# Button: `StreamlineButton`

A button runs an action on the current screen.

**Use it** for what people do here, named with a verb, such as Save a draft.

**Use instead:**

- [`StreamlineLink`](link.md) to take people to another page.
- [`StreamlineIconButton`](icon-button.md) where there is no room for words and everyone knows the symbol.
- [`StreamlineSplitButton`](split-button.md) for an action that comes in a few variants.

## How it is made

`StreamlineButton(…)`

- `required VoidCallback? onPressed`: Called when pressed; null disables the button.
- `required Widget child`: The label, usually a `Text`, shown in capitals.
- `VoidCallback? onLongPress`: Called on a long press.
- `Widget? icon`: An icon before the label.
- `bool isDestructiveAction = false`: Whether the action destroys something.
- `bool small = false`: Whether the button is lower, 36 instead of 46, for toolbars and dense rows.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `String? semanticLabel`: The name for a screen reader, in place of the label.
- `WidgetStatesController? statesController`: The button's states, to read or to set.

`StreamlineButton.primary(…)`: A button in the accent colour, for the main action of a screen.

`StreamlineButton.chrome(…)`: A button of chrome, with the label engraved in it.

`StreamlineButton.text(…)`: A button without a surface, its label in the accent colour, for the least important actions.

## Save a draft

Save the draft, then reset the example to try the action again.

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
      StreamlineButton.primary(
        onPressed: saved ? null : () => setState(() => saved = true),
        child: Text(saved ? 'Draft saved' : 'Save draft'),
      ),
      StreamlineButton(
        onPressed: saved ? () => setState(() => saved = false) : null,
        child: const Text('Reset'),
      ),
    ],
  );
}
```

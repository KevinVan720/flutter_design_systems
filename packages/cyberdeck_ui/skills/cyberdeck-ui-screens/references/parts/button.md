# Button: `CyberdeckButton`

A button runs an action on the current screen.

**Use it** for what people do here, named with a verb, such as Save a draft.

**Use instead:**

- [`CyberdeckLink`](link.md) to take people to another page.
- [`CyberdeckIconButton`](icon-button.md) where there is no room for words and everyone knows the symbol.
- [`CyberdeckSplitButton`](split-button.md) for an action that comes in a few variants.

## How it is made

`CyberdeckButton(…)`

- `required VoidCallback? onPressed`: Called when the button is pressed; null turns it off.
- `required Widget child`: The label: usually a `Text`, set in capitals.
- `VoidCallback? onLongPress`: Called when the button is held.
- `Widget? icon`: An icon before the label.
- `bool isDestructiveAction = false`: Whether the action destroys something.
- `FocusNode? focusNode`: The button's focus node.
- `bool autofocus = false`: Whether the button takes focus when it first appears.
- `String? semanticLabel`: What a screen reader says, when the label is not enough.
- `WidgetStatesController? statesController`: Its states, to read or to set.

`CyberdeckButton.primary(…)`: The main button of a page, which is filled.

`CyberdeckButton.text(…)`: A button without an outline.

## Save a draft

Save the draft, then reset the example to try the action again.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
      CyberdeckButton.primary(
        onPressed: saved ? null : () => setState(() => saved = true),
        child: Text(saved ? 'Draft saved' : 'Save draft'),
      ),
      CyberdeckButton(
        onPressed: saved ? () => setState(() => saved = false) : null,
        child: const Text('Reset'),
      ),
    ],
  );
}
```

# Button: `CyberdeckButton`

A button runs an action on the current screen.

**Use it** for what people do here, named with a verb, such as Save a draft.

**Use instead:**

- [`CyberdeckLink`](link.md) to take people to another page.
- [`CyberdeckIconButton`](icon-button.md) where there is no room for words and everyone knows the symbol.
- [`CyberdeckSplitButton`](split-button.md) for an action that comes in a few variants.

## How it is made

`CyberdeckButton(…)`

- `required VoidCallback? onPressed`: Called when pressed; null disables it.
- `required Widget child`: The label.
- `VoidCallback? onLongPress`: Called on a long press.
- `Widget? icon`: The icon before the label.
- `bool isDestructiveAction = false`: Whether it deletes something: it is red.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `String? semanticLabel`: The name for a screen reader; null reads the label.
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

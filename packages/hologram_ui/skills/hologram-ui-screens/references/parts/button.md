# Button: `HologramButton`

A button runs an action on the current screen.

**Use it** for what people do here, named with a verb, such as Save a draft.

**Use instead:**

- [`HologramLink`](link.md) to take people to another page.
- [`HologramIconButton`](icon-button.md) where there is no room for words and everyone knows the symbol.
- [`HologramSplitButton`](split-button.md) for an action that comes in a few variants.

## How it is made

`HologramButton(…)`

- `required VoidCallback? onPressed`: Called on a tap or Enter; null turns the button off.
- `required Widget child`: The words: usually a `Text`.
- `VoidCallback? onLongPress`: Called on a long press.
- `Widget? icon`: A glyph before the words.
- `bool isDestructiveAction = false`: Whether the action destroys something: the danger light.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `String? semanticLabel`: What a screen reader says in place of the words.
- `WidgetStatesController? statesController`: The states of the button, to read or to set.

`HologramButton.primary(…)`: A button for the main action of a page.

`HologramButton.text(…)`: A button for a less important action, with only a label.

## Save a draft

Save the draft, then reset the example to try the action again.

```dart
import 'package:hologram_ui/hologram_ui.dart';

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
      HologramButton.primary(
        onPressed: saved ? null : () => setState(() => saved = true),
        child: Text(saved ? 'Draft saved' : 'Save draft'),
      ),
      HologramButton(
        onPressed: saved ? () => setState(() => saved = false) : null,
        child: const Text('Reset'),
      ),
    ],
  );
}
```

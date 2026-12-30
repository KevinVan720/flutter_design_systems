# Button: `PixelButton`

A button runs an action on the current screen.

**Use it** for what people do here, named with a verb, such as Save a draft.

**Use instead:**

- [`PixelLink`](link.md) to take people to another page.
- [`PixelIconButton`](icon-button.md) where there is no room for words and everyone knows the symbol.
- [`PixelSplitButton`](split-button.md) for an action that comes in a few variants.

## How it is made

`PixelButton(…)`

- `required VoidCallback? onPressed`: Called when the key is pressed; null turns it off.
- `required Widget child`: The label: usually a `Text`.
- `VoidCallback? onLongPress`: Called when the key is held.
- `Widget? icon`: A glyph before the label: usually a `PixelIcon`.
- `bool isDestructiveAction = false`: Whether the action destroys something: the danger colour.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `String? semanticLabel`: What a screen reader says, when the label is not enough.
- `WidgetStatesController? statesController`: Its states, to read them or hold one on (as a state sheet does).

`PixelButton.primary(…)`: A key in the fill colour: the screen's main action.

`PixelButton.text(…)`: Words in the link colour with no key: the least of a screen's actions.

Used with it: [`PixelGrid`](drawn-in-pixels.md).

## Save a draft

Save the draft, then reset the example to try the action again.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

class SaveDraft extends StatefulWidget {
  const SaveDraft({super.key});
  @override
  State<SaveDraft> createState() => _SaveDraftState();
}

class _SaveDraftState extends State<SaveDraft> {
  bool saved = false;

  @override
  Widget build(BuildContext context) {
    final gap = PixelGrid.of(context).art(6);
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: gap,
      runSpacing: gap,
      children: [
        PixelButton.primary(
          onPressed: saved ? null : () => setState(() => saved = true),
          child: Text(saved ? 'Draft saved' : 'Save draft'),
        ),
        PixelButton(
          onPressed: saved ? () => setState(() => saved = false) : null,
          child: const Text('Reset'),
        ),
      ],
    );
  }
}
```

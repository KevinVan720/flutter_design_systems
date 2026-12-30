# Button: `AntButton`

A button runs an action on the current screen.

**Use it** for what people do here, named with a verb, such as Save a draft.

**Use instead:**

- [`AntLink`](link.md) to take people to another page.
- [`AntButton.icon`](icon-button.md) where there is no room for words and everyone knows the symbol.
- [`AntCompact`](split-button.md) for an action that comes in a few variants.

## How it is made

`AntButton(…)`

- `required VoidCallback? onPressed`: Called on a press; null turns the button off.
- `required Widget child`: The words; null for one that holds an icon alone.
- `VoidCallback? onLongPress`: Called on a long press.
- `Widget? icon`: An icon beside them.
- `bool iconAtEnd = false`: Whether the icon stands after the words.
- `AntButtonType type = AntButtonType.standard`: How much it stands out.
- `bool danger = false`: Whether it destroys something.
- `bool ghost = false`: Whether it has no ground of its own, for a picture or a coloured one.
- `AntButtonShape shape = AntButtonShape.standard`: Its outline.
- `AntSize size = AntSize.middle`: How large it is.
- `bool loading = false`: Whether its work goes on.
- `bool block = false`: Whether it is as wide as its place.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `String? semanticLabel`: What a screen reader reads instead of the text.
- `WidgetStatesController? statesController`: Its states, to read or to set.

`AntButton.icon(…)`: A button that holds one icon, as wide as it is high. Without `child`, `iconAtEnd`, `block`.

## Its pieces

`AntButtonShape`: `standard`, `round`, `circle`

`AntButtonType`: `standard`, `primary`, `dashed`, `filled`, `text`, `link`

`AntSize`: `small`, `middle`, `large`

## Save a draft

Save the draft, then reset the example to try the action again.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
      AntButton(
        type: AntButtonType.primary,
        onPressed: saved ? null : () => setState(() => saved = true),
        child: Text(saved ? 'Draft saved' : 'Save draft'),
      ),
      AntButton(
        onPressed: saved ? () => setState(() => saved = false) : null,
        child: const Text('Reset'),
      ),
    ],
  );
}
```

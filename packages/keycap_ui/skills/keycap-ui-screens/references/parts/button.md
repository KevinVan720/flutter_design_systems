# Button: `KeycapButton`

A button runs an action on the current screen.

**Use it** for what people do here, named with a verb, such as Save a draft.

**Use instead:**

- [`KeycapLink`](link.md) to take people to another page.
- [`KeycapIconButton`](icon-button.md) where there is no room for words and everyone knows the symbol.
- [`KeycapSplitButton`](split-button.md) for an action that comes in a few variants.

## How it is made

`KeycapButton(…)`

- `required VoidCallback? onPressed`: Called when the key is pressed; null turns it off.
- `required Widget child`: The legend: usually a `Text`.
- `VoidCallback? onLongPress`: Called when the key is held.
- `Widget? icon`: An icon before the legend.
- `bool isDestructiveAction = false`: Whether the action destroys something.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `String? semanticLabel`: The name for a screen reader, if the label isn't enough.

`KeycapButton.modifier(…)`: A darker button, for a less important action beside the main one.

`KeycapButton.accent(…)`: A button in the accent colour, for the main action of a screen.

`KeycapButton.text(…)`: A button without a surface, for the least important actions.

## Save a draft

Save the draft, then reset the example to try the action again.

```dart
import 'package:keycap_ui/keycap_ui.dart';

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
      KeycapButton.accent(
        onPressed: saved ? null : () => setState(() => saved = true),
        child: Text(saved ? 'Draft saved' : 'Save draft'),
      ),
      KeycapButton(
        onPressed: saved ? () => setState(() => saved = false) : null,
        child: const Text('Reset'),
      ),
    ],
  );
}
```

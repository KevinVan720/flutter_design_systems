# Button: `PolariscopeButton`

A button runs an action on the current screen.

**Use it** for what people do here, named with a verb, such as Save a draft.

**Use instead:**

- [`PolariscopeLink`](link.md) to take people to another page.
- [`PolariscopeIconButton`](icon-button.md) where there is no room for words and everyone knows the symbol.
- [`PolariscopeSplitButton`](split-button.md) for an action that comes in a few variants.

## How it is made

`PolariscopeButton(…)`

- `required VoidCallback? onPressed`: Called when the key is pressed; null turns it off (annealed: no stress).
- `required Widget child`: The label: usually a `Text`.
- `VoidCallback? onLongPress`: Called when the key is held.
- `Widget? icon`: A glyph before the label: usually a `PolariscopeIcon`.
- `bool isDestructiveAction = false`: Whether the action destroys something: the danger ink.
- `bool small = false`: The compact size, for rows and bars.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `String? semanticLabel`: The name for a screen reader; the label when null.
- `WidgetStatesController? statesController`: The states it shows; null creates a controller.

`PolariscopeButton.primary(…)`: A filled button, for the main action of a screen.

`PolariscopeButton.text(…)`: A button without an edge, for the least important action.

## Save a draft

Save the draft, then reset the example to try the action again.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
      PolariscopeButton.primary(
        onPressed: saved ? null : () => setState(() => saved = true),
        child: Text(saved ? 'Draft saved' : 'Save draft'),
      ),
      PolariscopeButton(
        onPressed: saved ? () => setState(() => saved = false) : null,
        child: const Text('Reset'),
      ),
    ],
  );
}
```

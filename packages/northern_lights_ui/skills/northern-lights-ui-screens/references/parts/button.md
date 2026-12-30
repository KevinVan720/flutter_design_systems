# Button: `AuroraButton`

A button runs an action on the current screen.

**Use it** for what people do here, named with a verb, such as Save a draft.

**Use instead:**

- [`AuroraLink`](link.md) to take people to another page.
- [`AuroraIconButton`](icon-button.md) where there is no room for words and everyone knows the symbol.
- [`AuroraSplitButton`](split-button.md) for an action that comes in a few variants.

## How it is made

`AuroraButton(…)`

- `required VoidCallback? onPressed`: Called when the button is pressed. Null disables it.
- `required Widget child`: The label, usually a `Text`.
- `VoidCallback? onLongPress`: Called when the button is held down.
- `Widget? icon`: An icon before the label, usually an `AuroraIcon`.
- `bool isDestructiveAction = false`: Whether the action deletes or ends something. The label turns red.
- `bool loading = false`: Whether the action is still running. Light moves round the button's edge, and presses are ignored.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `String? semanticLabel`: The name for a screen reader; null reads the label.
- `WidgetStatesController? statesController`: Its states, to read or to set.

`AuroraButton.primary(…)`: The main button of a page, with light at its lower edge.

`AuroraButton.text(…)`: A button without a background until it is used.

## Save a draft

Save the draft, then reset the example to try the action again.

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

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
      AuroraButton.primary(
        onPressed: saved ? null : () => setState(() => saved = true),
        child: Text(saved ? 'Draft saved' : 'Save draft'),
      ),
      AuroraButton(
        onPressed: saved ? () => setState(() => saved = false) : null,
        child: const Text('Reset'),
      ),
    ],
  );
}
```

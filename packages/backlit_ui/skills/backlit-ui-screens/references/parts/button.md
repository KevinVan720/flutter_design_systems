# Button: `BacklitButton`

A button runs an action on the current screen.

**Use it** for what people do here, named with a verb, such as Save a draft.

**Use instead:**

- [`BacklitLink`](link.md) to take people to another page.
- [`BacklitIconButton`](icon-button.md) where there is no room for words and everyone knows the symbol.
- [`BacklitSplitButton`](split-button.md) for an action that comes in a few variants.

## How it is made

`BacklitButton(…)`

- `required VoidCallback? onPressed`: Called when it is pressed; null turns it off.
- `required Widget child`: The label: usually a `Text`.
- `VoidCallback? onLongPress`: Called when it is held.
- `Widget? icon`: An icon before the label: usually a `BacklitIcon`.
- `bool isDestructiveAction = false`: Whether the action destroys something: red words.
- `bool loading = false`: Whether work goes on: a light runs round its edge, and it takes no press.
- `FocusNode? focusNode`: Its focus; its own when null.
- `bool autofocus = false`: Whether it takes the focus when the page opens.
- `String? semanticLabel`: What a screen reader hears in place of the label.
- `WidgetStatesController? statesController`: Its states, to read or to set.

`BacklitButton.primary(…)`: The main action, with a lamp behind it.

`BacklitButton.text(…)`: Words alone, with a panel under a pointer, a press or the keyboard.

## Save a draft

Save the draft, then reset the example to try the action again.

```dart
import 'package:backlit_ui/backlit_ui.dart';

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
    spacing: 24,
    runSpacing: 24,
    children: [
      BacklitButton.primary(
        onPressed: saved ? null : () => setState(() => saved = true),
        child: Text(saved ? 'Draft saved' : 'Save draft'),
      ),
      BacklitButton(
        onPressed: saved ? () => setState(() => saved = false) : null,
        child: const Text('Reset'),
      ),
    ],
  );
}
```

# Button: `HyperButton`

A button runs an action on the current screen.

**Use it** for what people do here, named with a verb, such as Save a draft.

**Use instead:**

- [`HyperLink`](link.md) to take people to another page.
- [`HyperIconButton`](icon-button.md) where there is no room for words and everyone knows the symbol.
- [`HyperSplitButton`](split-button.md) for an action that comes in a few variants.

## How it is made

`HyperButton(…)`

- `required VoidCallback? onPressed`: Called when the button is pressed. Null disables it.
- `required Widget child`: The label, usually a `Text`.
- `VoidCallback? onLongPress`: Called when the button is held down.
- `Widget? icon`: An icon before the label, usually a `HyperIcon`.
- `bool isDestructiveAction = false`: Whether the action deletes or ends something. The label turns red.
- `bool loading = false`: Whether the action is still running. A ring turns in the button, and presses are ignored.
- `HyperButtonSize size = HyperButtonSize.large`: How large it is.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `String? semanticLabel`: What a screen reader reads instead of the text.
- `WidgetStatesController? statesController`: Its states, to read or to set.

`HyperButton.primary(…)`: The main action, in the accent.

`HyperButton.text(…)`: Words alone, with a face under a pointer, a press or the keyboard.

## Its pieces

`HyperButtonSize`: `large`, `medium`, `small`

## Save a draft

Save the draft, then reset the example to try the action again.

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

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
      HyperButton.primary(
        onPressed: saved ? null : () => setState(() => saved = true),
        child: Text(saved ? 'Draft saved' : 'Save draft'),
      ),
      HyperButton(
        onPressed: saved ? () => setState(() => saved = false) : null,
        child: const Text('Reset'),
      ),
    ],
  );
}
```

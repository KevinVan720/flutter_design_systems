# Button: `WeButton`

A button runs an action on the current screen.

**Use it** for what people do here, named with a verb, such as Save a draft.

**Use instead:**

- [`WeLink`](link.md) to take people to another page.
- [`WeIconButton`](icon-button.md) where there is no room for words and everyone knows the symbol.
- [`WeSplitButton`](split-button.md) for an action that comes in a few variants.

## How it is made

`WeButton(…)`

- `required VoidCallback? onPressed`: Called when pressed; null disables it.
- `required Widget child`: The text.
- `VoidCallback? onLongPress`: Called on a long press.
- `Widget? icon`: An icon before the label.
- `bool isDestructiveAction = false`: Whether it deletes something.
- `bool loading = false`: Whether it is busy: it shows a spinner, and a press does nothing.
- `WeButtonSize size = WeButtonSize.large`: The size.
- `bool expand = false`: Whether it takes all the width there is.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `String? semanticLabel`: The name for a screen reader; the label when null.
- `WidgetStatesController? statesController`: The states it shows; null creates a controller.

`WeButton.primary(…)`: A green button, for the main button of a page.

`WeButton.text(…)`: A button without a background, in the colour of a link.

## Its pieces

`WeButtonSize`: `large`, `medium`, `small`, `mini`

## Save a draft

Save the draft, then reset the example to try the action again.

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
      WeButton.primary(
        onPressed: saved ? null : () => setState(() => saved = true),
        child: Text(saved ? 'Draft saved' : 'Save draft'),
      ),
      WeButton(
        onPressed: saved ? () => setState(() => saved = false) : null,
        child: const Text('Reset'),
      ),
    ],
  );
}
```

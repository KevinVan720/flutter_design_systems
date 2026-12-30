# Button: `BrutalButton`

A button runs an action on the current screen.

**Use it** for what people do here, named with a verb, such as Save a draft.

**Use instead:**

- [`BrutalLink`](link.md) to take people to another page.
- [`BrutalIconButton`](icon-button.md) where there is no room for words and everyone knows the symbol.
- [`BrutalSplitButton`](split-button.md) for an action that comes in a few variants.

## How it is made

`BrutalButton(…)`

- `required VoidCallback? onPressed`: Called when it is pressed; null disables the button.
- `required Widget child`: The label: a `Text` or any widget.
- `Widget? icon`: An icon before the label.
- `bool isDestructiveAction = false`: Whether the action destroys something; it is then in the danger colour.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `VoidCallback? onLongPress`: Called after a long press.
- `bool busy = false`: Whether its action is running: a spinner is in the place of the label, and a press does nothing.

`BrutalButton.filled(…)`: The main action of a page, in the accent colour.

`BrutalButton.text(…)`: A less important action: only a label with a line under it, which a press makes thicker.

## Save a draft

Save the draft, then reset the example to try the action again.

```dart
import 'package:brutal_ui/brutal_ui.dart';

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
      BrutalButton.filled(
        onPressed: saved ? null : () => setState(() => saved = true),
        child: Text(saved ? 'Draft saved' : 'Save draft'),
      ),
      BrutalButton(
        onPressed: saved ? () => setState(() => saved = false) : null,
        child: Text('Reset'),
      ),
    ],
  );
}
```

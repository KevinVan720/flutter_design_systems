# Button: `CarbonButton`

A button runs an action on the current screen.

**Use it** for what people do here, named with a verb, such as Save a draft.

**Use instead:**

- [`CarbonLink`](link.md) to take people to another page.
- [`CarbonIconButton`](icon-button.md) where there is no room for words and everyone knows the symbol.
- [`CarbonSplitButton`](split-button.md) for an action that comes in a few variants.

## How it is made

`CarbonButton(…)`

- `required VoidCallback? onPressed`: Called when pressed; null disables the button.
- `required Widget child`: The label, usually a `Text`.
- `Widget? icon`: An icon at its end, usually a `CarbonIcon`; on `CarbonButton.text` right after the label.
- `bool isDestructiveAction = false`: Whether it deletes something: it is red.
- `bool small = false`: Whether it is 32 high in place of 48.
- `bool expand = false`: Whether it fills the width.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `String? semanticLabel`: The name for a screen reader; null uses the label.

`CarbonButton.primary(…)`: Carbon's primary button, for the main action on a screen.

`CarbonButton.tertiary(…)`: Carbon's tertiary button, which has only a border: for a third action, or one that stands alone.

`CarbonButton.text(…)`: Carbon's ghost button, which is only text: for a small action in a row, a toolbar or a notification.

## Save a draft

Save the draft, then reset the example to try the action again.

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
      CarbonButton.primary(
        onPressed: saved ? null : () => setState(() => saved = true),
        child: Text(saved ? 'Draft saved' : 'Save draft'),
      ),
      CarbonButton(
        onPressed: saved ? () => setState(() => saved = false) : null,
        child: const Text('Reset'),
      ),
    ],
  );
}
```

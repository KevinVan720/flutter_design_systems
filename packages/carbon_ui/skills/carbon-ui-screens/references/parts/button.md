# Button: `CarbonButton`

A button runs an action on the current screen.

**Use it** for what people do here, named with a verb, such as Save a draft.

**Use instead:**

- [`CarbonLink`](link.md) to take people to another page.
- [`CarbonIconButton`](icon-button.md) where there is no room for words and everyone knows the symbol.
- [`CarbonSplitButton`](split-button.md) for an action that comes in a few variants.

## How it is made

`CarbonButton(…)`

- `required VoidCallback? onPressed`: Called on a press; null turns the button off.
- `required Widget child`: Its text.
- `Widget? icon`: An icon 16 from its end (16 px; `CarbonIcon` draws Carbon's 16 px drawing). On a ghost button it follows the label, 8 after it.
- `bool isDestructiveAction = false`: Whether it confirms a loss: Carbon's danger kind.
- `bool small = false`: Carbon's `sm` button (32 high, a 40 target) for a row, a toolbar or a tile's foot.
- `bool expand = false`: Whether it takes the width it is given, as a button in a fluid button set.
- `FocusNode? focusNode`: Its focus node.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `String? semanticLabel`: Its name for a screen reader, when its text is not.

`CarbonButton.primary(…)`: Carbon's `primary` button: the screen's main action.

`CarbonButton.tertiary(…)`: Carbon's `tertiary` button: outlined in `button-tertiary`, filled under a pointer; a third action, or one standing alone.

`CarbonButton.text(…)`: Carbon's `ghost` button: words alone in `link-primary`, a quiet action in a row, a toolbar or a notification.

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

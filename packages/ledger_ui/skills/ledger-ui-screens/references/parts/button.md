# Button: `LedgerButton`

A button runs an action on the current screen.

**Use it** for what people do here, named with a verb, such as Save a draft.

**Use instead:**

- [`LedgerMoreLink`](link.md) to take people to another page.
- [`LedgerIconButton`](icon-button.md) where there is no room for words and everyone knows the symbol.
- [`LedgerSplitButton`](split-button.md) for an action that comes in a few variants.

## How it is made

`LedgerButton(label, …)`

- `Widget label`: Its label.
- `required VoidCallback? onPressed`: Called when pressed; null disables it.
- `Widget? icon`: Its icon.
- `bool iconAfter = false`: Whether the icon is after the label.
- `bool expand = false`: Whether it fills the width.
- `bool isDestructiveAction = false`: Whether it deletes something: it is red.
- `LedgerButtonSize size = LedgerButtonSize.large`: Its height.
- `String? semanticLabel`: The name for a screen reader; null reads the `label`.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

`LedgerButton.filled(…)`: A green button, for the one main action of a page.

`LedgerButton.ink(…)`: A dark button, for the main action of a sheet or a dialog.

`LedgerButton.text(…)`: A button without a border or a background.

## Its pieces

`LedgerButtonSize`: `small`, `medium`, `large`

## Save a draft

Save the draft, then reset the example to try the action again.

```dart
import 'package:ledger_ui/ledger_ui.dart';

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
      LedgerButton.filled(
        Text(saved ? 'Draft saved' : 'Save draft'),
        onPressed: saved ? null : () => setState(() => saved = true),
      ),
      LedgerButton(
        Text('Reset'),
        onPressed: saved ? () => setState(() => saved = false) : null,
      ),
    ],
  );
}
```

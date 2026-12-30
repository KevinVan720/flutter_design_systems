# Button: `MinimalButton`

A button runs an action on the current screen.

**Use it** for what people do here, named with a verb, such as Save a draft.

**Use instead:**

- [`MinimalLink`](link.md) to take people to another page.
- [`MinimalIconButton`](icon-button.md) where there is no room for words and everyone knows the symbol.
- [`MinimalSplitButton`](split-button.md) for an action that comes in a few variants.

## How it is made

`MinimalButton(…)`

- `required Widget child`: The label, usually a `Text`.
- `VoidCallback? onPressed`: Called when pressed; null disables the button.
- `MinimalButtonVariant variant = MinimalButtonVariant.primary`: What the button is for.
- `MinimalButtonSize size = MinimalButtonSize.medium`: Its height.
- `Widget? icon`: An icon before the label.
- `bool expand = false`: Whether it fills the width, up to `MinimalLayout.controlMax` on a window wider than a phone.
- `bool busy = false`: Whether its action is running: it shows a spinner and can't be pressed.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Its pieces

`MinimalButtonSize`: `small`, `medium`, `large`

`MinimalButtonVariant`: `primary`, `secondary`, `ghost`, `destructive`

## Save a draft

Save the draft, then reset the example to try the action again.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
      MinimalButton(
        onPressed: saved ? null : () => setState(() => saved = true),
        child: Text(saved ? 'Draft saved' : 'Save draft'),
      ),
      MinimalButton(
        variant: MinimalButtonVariant.secondary,
        onPressed: saved ? () => setState(() => saved = false) : null,
        child: Text('Reset'),
      ),
    ],
  );
}
```

# Button: `ComicButton`

A button runs an action on the current screen.

**Use it** for what people do here, named with a verb, such as Save a draft.

**Use instead:**

- [`ComicLink`](link.md) to take people to another page.
- [`ComicIconButton`](icon-button.md) where there is no room for words and everyone knows the symbol.
- [`ComicSplitButton`](split-button.md) for an action that comes in a few variants.

## How it is made

`ComicButton(…)`

- `required Widget child`: The label.
- `VoidCallback? onPressed`: Called when the button is pressed; null disables it.
- `Widget? icon`: An icon before the text; null for none.
- `Widget? leading`: A widget before the label, in place of `icon`.
- `ComicButtonSize size = ComicButtonSize.medium`: The size.
- `bool busy = false`: Whether its action is running: it shows a spinner and can't be pressed.
- `bool? showBusy`: Whether the spinner shows; as `busy` when null.
- `bool expand = false`: Whether the button fills the width it is given.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `bool isDestructiveAction = false`: Whether the action destroys something, such as deleting.

`ComicButton.filled(…)`: A button in the main colour, for the one main action of a page.

`ComicButton.text(…)`: A button without a box, for the least important actions.

## Its pieces

`ComicButtonSize`: `small`, `medium`, `large`

## Save a draft

Save the draft, then reset the example to try the action again.

```dart
import 'package:comic_ui/comic_ui.dart';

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
      ComicButton.filled(
        onPressed: saved ? null : () => setState(() => saved = true),
        child: Text(saved ? 'Draft saved' : 'Save draft'),
      ),
      ComicButton(
        onPressed: saved ? () => setState(() => saved = false) : null,
        child: Text('Reset'),
      ),
    ],
  );
}
```

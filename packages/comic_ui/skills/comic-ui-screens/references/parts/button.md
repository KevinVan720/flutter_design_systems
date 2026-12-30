# Button: `ComicButton`

A button runs an action on the current screen.

**Use it** for what people do here, named with a verb, such as Save a draft.

**Use instead:**

- [`ComicLink`](link.md) to take people to another page.
- [`ComicIconButton`](icon-button.md) where there is no room for words and everyone knows the symbol.
- [`ComicSplitButton`](split-button.md) for an action that comes in a few variants.

## How it is made

`ComicButton(…)`

- `required Widget child`: The widget shown on the control.
- `VoidCallback? onPressed`: Runs the action. Pass null to disable it.
- `Widget? icon`: Adds an icon to the component.
- `Widget? leading`: Places a widget before the label.
- `ComicButtonSize size = ComicButtonSize.medium`: Selects a small, medium or large button.
- `bool busy = false`: Suppresses activation while the action is in progress.
- `bool? showBusy`: Overrides whether the busy indicator is visible.
- `bool expand = false`: Whether the button fills the width it is given.
- `FocusNode? focusNode`: Supplies the FocusNode owned by the caller.
- `bool autofocus = false`: Requests keyboard focus when the control first appears.
- `bool isDestructiveAction = false`: Applies the destructive action treatment.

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

# Button: `RetroDesktopButton`

A button runs an action on the current screen.

**Use it** for what people do here, named with a verb, such as Save a draft.

**Use instead:**

- [`RetroDesktopLink`](link.md) to take people to another page.
- [`RetroDesktopIconButton`](icon-button.md) where there is no room for words and everyone knows the symbol.
- [`RetroDesktopSplitButton`](split-button.md) for an action that comes in a few variants.

## How it is made

`RetroDesktopButton(label, …)`

- `Widget label`: Text shown on the action.
- `VoidCallback? onPressed`: Runs the action. Pass null to disable it.
- `bool isDefaultAction = false`: Draws the default action with a ringed frame.
- `bool isDestructiveAction = false`: Marks an action that deletes or destroys.
- `RetroDesktopButtonSize size = RetroDesktopButtonSize.medium`: Selects the size of the button.
- `bool wide = false`: Fills the available width below 600 logical pixels.
- `bool busy = false`: Blocks repeated activation while the action is in progress.
- `bool? showBusy`: Controls whether the hourglass is drawn.
- `FocusNode? focusNode`: Uses a focus node owned by the caller.
- `bool autofocus = false`: Requests keyboard focus when the button appears.
- `Widget? icon`: Adds an icon beside the label.
- `Widget? mark`: Supplies a custom leading widget.
- `bool iconOnPhone = false`: Shows only the icon on a phone.

`RetroDesktopButton.text(…)`: Creates a button with no surface at rest, as Material's `TextButton`. Without `isDefaultAction`, `iconOnPhone`.

## Its pieces

`RetroDesktopButtonSize`: `small`, `medium`, `large`

Used with it: [`RetroDesktopSurface`](page.md).

## Save a draft

Save the draft, then reset the example to try the action again.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class SaveDraft extends StatefulWidget {
  const SaveDraft({super.key});
  @override
  State<SaveDraft> createState() => _SaveDraftState();
}

class _SaveDraftState extends State<SaveDraft> {
  bool saved = false;

  @override
  Widget build(BuildContext context) => RetroDesktopSurface(
    child: Wrap(
      alignment: WrapAlignment.center,
      spacing: 12,
      runSpacing: 12,
      children: [
        RetroDesktopButton(
          Text(saved ? 'Draft saved' : 'Save draft'),
          isDefaultAction: true,
          onPressed: saved ? null : () => setState(() => saved = true),
        ),
        RetroDesktopButton(
          Text('Reset'),
          onPressed: saved ? () => setState(() => saved = false) : null,
        ),
      ],
    ),
  );
}
```

# Button: `RetroDesktopButton`

A button runs an action on the current screen.

**Use it** for what people do here, named with a verb, such as Save a draft.

**Use instead:**

- [`RetroDesktopLink`](link.md) to take people to another page.
- [`RetroDesktopIconButton`](icon-button.md) where there is no room for words and everyone knows the symbol.
- [`RetroDesktopSplitButton`](split-button.md) for an action that comes in a few variants.

## How it is made

`RetroDesktopButton(label, …)`

- `Widget label`: The label.
- `VoidCallback? onPressed`: Called when pressed; null disables it.
- `bool isDefaultAction = false`: Whether it is the main button of the window, the one that Enter presses.
- `bool isDestructiveAction = false`: Whether it deletes something: a stop sign is before the label, unless you give an `icon` or a `mark`.
- `RetroDesktopButtonSize size = RetroDesktopButtonSize.medium`: Its size.
- `bool wide = false`: Whether it fills the width in a window less than 600 wide.
- `bool busy = false`: Whether the action is going on: it shows a loading mark and can't be pressed.
- `bool? showBusy`: Whether to show the loading mark; null follows `busy`.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `Widget? icon`: The icon beside the label.
- `Widget? mark`: What is before the icon and the label, such as an avatar.
- `bool iconOnPhone = false`: Whether only the `icon` is shown in a window less than 1024 wide.

`RetroDesktopButton.text(…)`: A button without a border, for a minor action. Without `isDefaultAction`, `iconOnPhone`.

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

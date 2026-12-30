# Button: `SpectrumButton`

A button runs an action on the current screen.

**Use it** for what people do here, named with a verb, such as Save a draft.

**Use instead:**

- [`SpectrumLink`](link.md) to take people to another page.
- [`SpectrumActionButton.icon`](icon-button.md) where there is no room for words and everyone knows the symbol.
- [`SpectrumSplitButton`](split-button.md) for an action that comes in a few variants.

## How it is made

`SpectrumButton(…)`

- `required VoidCallback? onPressed`: Called when the button is pressed. Null disables it.
- `required Widget child`: The label, usually a `Text`.
- `VoidCallback? onLongPress`: Called when the button is held down.
- `Widget? icon`: An icon before the label, usually a `SpectrumIcon`.
- `SpectrumButtonVariant variant = SpectrumButtonVariant.primary`: What the button is for: `accent` for the one main action of a page, `primary` and `secondary` for others, `negative` for one that deletes.
- `SpectrumFillStyle? fillStyle`: Filled, or with an outline. When null, the theme's `outlinedButtons` says it.
- `SpectrumSize size = SpectrumSize.m`: How large it is, from `SpectrumSize.xs` to `SpectrumSize.xl`.
- `SpectrumStaticColor? staticColor`: White or black, for a button on a picture or a coloured background.
- `bool pending = false`: Whether the action is still running. A ring takes the place of the words after a second, and presses are ignored.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `String? semanticLabel`: The name for a screen reader; the label when null.
- `WidgetStatesController? statesController`: The states it shows; null creates a controller.

`SpectrumButton.icon(…)`: A button with only an icon. Without `child`.

## Its pieces

`SpectrumButtonVariant`: `primary`, `secondary`, `accent`, `negative`, `premium`, `genai`

`SpectrumFillStyle`: `fill`, `outline`

`SpectrumSize`: `xs`, `s`, `m`, `l`, `xl`

`SpectrumStaticColor`: `white`, `black`

## Save a draft

Save the draft, then reset the example to try the action again.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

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
      SpectrumButton(
        variant: SpectrumButtonVariant.accent,
        onPressed: saved ? null : () => setState(() => saved = true),
        child: Text(saved ? 'Draft saved' : 'Save draft'),
      ),
      SpectrumButton(
        variant: SpectrumButtonVariant.secondary,
        onPressed: saved ? () => setState(() => saved = false) : null,
        child: const Text('Reset'),
      ),
    ],
  );
}
```

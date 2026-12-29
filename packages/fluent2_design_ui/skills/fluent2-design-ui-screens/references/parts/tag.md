# Tag: `Fluent2Tag`

A tag is a word or two that says what state or kind an item is.

**Use it** beside an item, for a state such as Draft or Paid.

**Use instead:**

- [`Fluent2Badge`](badge.md) for a number.
- [`Fluent2InteractionTag`](chips.md) for a filter people press.
- [`Fluent2MessageBar`](banner.md) for a state of the whole page.

## How it is made

`Fluent2Tag(label, …)`

- `Widget label`: The tag's label.
- `Widget? secondary`: A second line under the label (the medium size only).
- `Widget? icon`: An icon before the label.
- `String? avatar`: Places an avatar alongside the tag’s label.
- `Fluent2TagAppearance appearance = Fluent2TagAppearance.filled`: Selects the component’s visual treatment.
- `Fluent2TagSize size = Fluent2TagSize.medium`: Selects the size of the component.
- `Fluent2TagShape shape = Fluent2TagShape.rounded`: Chooses the outline of the component.
- `VoidCallback? onDeleted`: Runs when the reader removes the tag.
- `bool enabled = true`: False draws the disabled style (a dismissible tag goes inert).
- `String? deleteLabel`: Names the remove action for assistive technology.
- `FocusNode? focusNode`: Supplies a focus node owned and disposed by the caller.
- `bool autofocus = false`: Requests focus when the control first appears.

## Its pieces

`Fluent2TagAppearance`: `filled`, `outline`, `brand`

`Fluent2TagShape`: `rounded`, `circular`

`Fluent2TagSize`: `medium`, `small`, `extraSmall`

Used with it: [`Fluent2Button`](button.md).

## Label a draft

The item starts as Draft. Publish it to change its tag, then return it to Draft.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class LabelDraft extends StatefulWidget {
  const LabelDraft({super.key});
  @override
  State<LabelDraft> createState() => _LabelDraftState();
}

class _LabelDraftState extends State<LabelDraft> {
  bool published = false;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Fluent2Tag(Text(published ? 'Published' : 'Draft')),
        const SizedBox(height: 12),
        Fluent2Button(
          onPressed: () => setState(() => published = !published),
          child: Text(published ? 'Return to draft' : 'Publish'),
        ),
      ],
    ),
  );
}
```

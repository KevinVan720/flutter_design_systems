# Multi-select: `PixelTagInput`

A multi-select is a field that holds several answers from a list.

**Use it** for labels, people or other items from a list too long to show.

**Use instead:**

- [`PixelCheckboxGroup`](checkbox-group.md) for a few answers that can all be in view.
- [`PixelSelect`](select.md) for one answer.
- [`PixelChip`](chips.md) for a few filters above a list.

## How it is made

`PixelTagInput<T>(…)`

- `required List<T> values`: The choices made, as tags in the well.
- `required ValueChanged<List<T>> onChanged`: Called with the choices after a change.
- `Iterable<T> options = const []`: What typing suggests.
- `String Function(T) displayStringForOption = _words`: A value's words.
- `T? Function(String)? onCreate`: Makes a value of typed words; null takes only the options.
- `int? maxTags`: The most tags it takes; null, no limit.
- `List<String> separators = const [',']`: Typed text that ends a tag.
- `TextEditingController? controller`: The words being typed; null, its own.
- `FocusNode? focusNode`: The typing line's focus node.
- `String? labelText`: The words over the well.
- `String? hintText`: The words on an empty typing line while no tag is chosen.
- `String? helperText`: Help under the well.
- `String? errorText`: What is wrong, under the well.
- `bool enabled = true`: Whether it takes input.
- `PixelStyle? menuStyle`: Overrides, over `PixelThemeData.menuStyle`, for the suggestions, as `PixelMenuWindow.style` and `PixelMenuRow.style` read them.

Used with it: [`PixelGapY`](page.md), [`PixelText`](drawn-in-pixels.md).

## Tag a draft

Add Home or Travel to the draft, then remove a label and read the updated list below.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

class TagDraft extends StatefulWidget {
  const TagDraft({super.key});

  @override
  State<TagDraft> createState() => _TagDraftState();
}

class _TagDraftState extends State<TagDraft> {
  List<String> labels = ['Work'];

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        PixelTagInput<String>(
          labelText: 'Labels',
          options: const ['Work', 'Home', 'Travel'],
          values: labels,
          onChanged: (next) => setState(() => labels = next),
        ),
        const PixelGapY(6),
        PixelText(
          labels.isEmpty ? 'No labels' : 'Draft labels: ${labels.join(', ')}',
        ),
      ],
    ),
  );
}
```

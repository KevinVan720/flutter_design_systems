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
- `String Function(T) displayStringForOption = _words`: The text of a value.
- `T? Function(String)? onCreate`: Makes a value of typed words; null takes only the options.
- `int? maxTags`: The most tags; null for any number.
- `List<String> separators = const [',']`: The characters that end a tag, besides Enter.
- `TextEditingController? controller`: The controller of the text; null creates one.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? labelText`: The words over the well.
- `String? hintText`: Shown while there are no values.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it.
- `bool enabled = true`: Whether it can be used.
- `PixelStyle? menuStyle`: The style of the list of options, over `PixelThemeData.menuStyle`.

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

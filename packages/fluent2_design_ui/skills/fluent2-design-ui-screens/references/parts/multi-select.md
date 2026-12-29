# Multi-select: `Fluent2MultiSelect`

A multi-select is a field that holds several answers from a list.

**Use it** for labels, people or other items from a list too long to show.

**Use instead:**

- [`Fluent2CheckboxGroup`](checkbox-group.md) for a few answers that can all be in view.
- [`Fluent2Select`](select.md) for one answer.
- [`Fluent2InteractionTag`](chips.md) for a few filters above a list.

## How it is made

`Fluent2MultiSelect<T>(…)`

- `required List<Fluent2Option<T>> options`: Labels available to attach.
- `required List<T> selected`: Labels already on the draft.
- `required ValueChanged<List<T>>? onChanged`: Receives the updated collection after an addition or removal.
- `String? semanticLabel`: Names the collection of selected tags.
- `String? hintText`: The input's empty words; null is "Add people" in the app's language.
- `Widget? hint`: `hintText` as a widget of the app's own, drawn in its place in the placeholder's type and text colour; `hintText` (or a `Text`'s words) still names the field to a screen reader.
- `Fluent2InputAppearance appearance = Fluent2InputAppearance.outline`
- `Fluent2MultiSelectSize size = Fluent2MultiSelectSize.medium`: Fluent's `size`: how large it is drawn.
- `bool invalid = false`
- `FocusNode? focusNode`
- `bool autofocus = false`
- `FutureOr<Iterable<Fluent2Option<T>>> Function(String)? search`: Finds the options for the typed words, in place of filtering `options`: an app's own search, at once or on its way.
- `Duration? debounceDuration`: How long typing rests before `search` runs: one search a pause, not one a letter.

## Its pieces

`Fluent2InputAppearance`: `outline`, `underline`, `filledDarker`, `filledLighter`

`Fluent2MultiSelectSize`: `medium`, `large`

`Fluent2Option<T>(value, label, …)`

- `T value`: The value the option stands for.
- `String label`: The option's words.
- `Widget? labelWidget`: `label` as a widget of the app's own, drawn in its place; `label` still names it (for a screen reader, search and type-ahead).
- `Widget? icon`: The glyph before `label`; null shows none.
- `String? secondary`: Quieter words at the option's end; null shows none.
- `bool enabled = true`: False draws the option disabled; it cannot be chosen.

## Tag a draft

Add Home or Travel to the draft, then remove a label and read the updated list below.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
        Fluent2MultiSelect<String>(
          semanticLabel: 'Labels',
          options: const [
            Fluent2Option('Work', 'Work'),
            Fluent2Option('Home', 'Home'),
            Fluent2Option('Travel', 'Travel'),
          ],
          selected: labels,
          onChanged: (next) => setState(() => labels = next),
        ),
        const SizedBox(height: 12),
        Text(
          labels.isEmpty ? 'No labels' : 'Draft labels: ${labels.join(', ')}',
        ),
      ],
    ),
  );
}
```

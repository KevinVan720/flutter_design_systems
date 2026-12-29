# Multi-select: `CyberdeckTagInput`

A multi-select is a field that holds several answers from a list.

**Use it** for labels, people or other items from a list too long to show.

**Use instead:**

- [`CyberdeckCheckboxGroup`](checkbox-group.md) for a few answers that can all be in view.
- [`CyberdeckSelect`](select.md) for one answer.
- [`CyberdeckChip`](chips.md) for a few filters above a list.

## How it is made

`CyberdeckTagInput<T>(…)`

- `required List<T> values`: Selected tag values.
- `required ValueChanged<List<T>> onChanged`: Called when tags are added or removed.
- `Iterable<T> options = const []`: Available autocomplete suggestions.
- `String Function(T) displayStringForOption = RawAutocomplete.defaultStringForOption`: Formats a tag as text.
- `T? Function(String)? onCreate`: Optional factory for creating new tags from typed text.
- `String? labelText`: Optional field label.
- `String? hintText`: Placeholder text.
- `String? errorText`: What is wrong, under the field; it draws the field in error and says it is invalid.
- `Widget? label`: The label above the field, any widget, in place of `labelText`.
- `Widget? hint`: The placeholder, any widget, in place of `hintText`.
- `Widget Function(BuildContext, T, Set<WidgetState>)? itemBuilder`: Builds a suggestion's row content, in the row's states (its fill and text colour stay the look's); null: `displayStringForOption`'s words.
- `CyberdeckStyle? menuStyle`: Overrides for its suggestions, over `CyberdeckThemeData.menuStyle`, as `CyberdeckMenu.style`.

## Tag a draft

Add Home or Travel to the draft, then remove a label and read the updated list below.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
        CyberdeckTagInput<String>(
          labelText: 'Labels',
          options: const ['Work', 'Home', 'Travel'],
          values: labels,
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

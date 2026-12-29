# Multi-select: `KeycapTagInput`

A multi-select is a field that holds several answers from a list.

**Use it** for labels, people or other items from a list too long to show.

**Use instead:**

- [`KeycapCheckboxGroup`](checkbox-group.md) for a few answers that can all be in view.
- [`KeycapSelect`](select.md) for one answer.
- [`KeycapChip`](chips.md) for a few filters above a list.

## How it is made

`KeycapTagInput<T>(…)`

- `required List<T> values`: The choices made.
- `required ValueChanged<List<T>> onChanged`: Called with the choices after a change.
- `List<T> options = const []`: What can be chosen.
- `RawOptionSearch<T>? search`: Looks the text up instead of filtering `options`.
- `Duration? debounceDuration`: How long the typing rests before `search` runs.
- `T? Function(String)? onCreate`: Makes a choice of text that match no option; null: options only.
- `String Function(T)? displayStringForOption`: An option's text; `toString` otherwise.
- `String? labelText`: The label above the field.
- `Widget? label`: The label as a widget, in place of `labelText`'s text.
- `Widget? helper`: Help as a widget, in place of `helperText`'s.
- `Widget? error`: What is wrong as a widget, in place of `errorText`'s.
- `String? hintText`: What the well says while empty.
- `Widget? hint`: The hint as a widget, in place of `hintText`'s text.
- `String? helperText`: Help under the well.
- `String? errorText`: What is wrong, under the well.
- `String? semanticLabel`: The field's name for a screen reader, when `labelText` is not shown.
- `String? deleteLabel`: A remove key's name for a screen reader; Keycap's "Delete" when null.
- `int? maxTags`: The most choices.
- `bool enabled = true`: Whether it takes choices.

## Tag a draft

Add Home or Travel to the draft, then remove a label and read the updated list below.

```dart
import 'package:keycap_ui/keycap_ui.dart';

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
        KeycapTagInput<String>(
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

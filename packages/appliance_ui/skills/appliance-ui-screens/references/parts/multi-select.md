# Multi-select: `ApplianceTagInput`

A multi-select is a field that holds several answers from a list.

**Use it** for labels, people or other items from a list too long to show.

**Use instead:**

- [`ApplianceCheckboxGroup`](checkbox-group.md) for a few answers that can all be in view.
- [`ApplianceSelect`](select.md) for one answer.
- [`ApplianceChip`](chips.md) for a few filters above a list.

## How it is made

`ApplianceTagInput<T>(…)`

- `required List<T> values`: Labels already on the draft.
- `required ValueChanged<List<T>>? onChanged`: Receives the updated collection after an addition or removal.
- `List<T> options = const []`: Labels available to attach.
- `RawOptionSearch<T>? search`: Looks the text up instead of filtering `options`.
- `Duration? debounceDuration`: How long the typing rests before `search` runs; null runs it at once.
- `T? Function(String)? onCreate`: Makes a choice of words typed that match no option; null: only options.
- `String Function(T)? displayStringForOption`: An option's words; `toString` otherwise.
- `String? labelText`: Names the collection of selected tags.
- `String? hintText`: What the well says while it is empty.
- `String? helperText`: Help under the well.
- `String? errorText`: What is wrong, under the well.
- `Widget? label`: The label as a widget, drawn over `labelText`: a `Text` keeps the label's lettering, any other widget is drawn as given.
- `Widget? hint`: The hint as a widget, drawn over `hintText` while the field is empty: a `Text` in the hint's print, any other widget as given.
- `Widget? helper`: The help as a widget, drawn over `helperText`: a `Text` in the help's print, any other widget as given.
- `Widget? error`: The error as a widget, drawn over `errorText` beside the fault lamp; given, the field is in error.
- `String? semanticLabel`: The field's name for a screen reader, when `labelText` is not shown.
- `String? deleteLabel`: A remove key's name for a screen reader; null says the reader's word (`RawWidgetsLocalizations.tagInputDeleteLabel`, "Remove").
- `int? maxTags`: The most choices.

## Tag a draft

Add Home or Travel to the draft, then remove a label and read the updated list below.

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
        ApplianceTagInput<String>(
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

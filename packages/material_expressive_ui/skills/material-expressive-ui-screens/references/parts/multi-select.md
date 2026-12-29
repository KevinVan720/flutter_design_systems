# Multi-select: `ExpressiveMultiSelect`

A multi-select is a field that holds several answers from a list.

**Use it** for labels, people or other items from a list too long to show.

**Use instead:**

- [`ExpressiveCheckboxGroup`](checkbox-group.md) for a few answers that can all be in view.
- [`ExpressiveSelect`](select.md) for one answer.
- [`ExpressiveChip`](chips.md) for a few filters above a list.

## How it is made

`ExpressiveMultiSelect<T>(…)`

- `required List<ExpressiveSelectOption<T>> options`: Labels available to attach.
- `required List<T> values`: Labels already on the draft.
- `required ValueChanged<List<T>>? onChanged`: Receives the updated collection after an addition or removal.
- `String? labelText`: Names the collection of selected tags.
- `String? hintText`: Shown in the field while it is empty.
- `int? maxValues`: At most this many values.
- `T? Function(String)? onCreate`: Makes a value of typed text; none can be made when null.
- `bool isError = false`: Whether the choice is wrong: the error outline.
- `FocusNode? focusNode`: The focus node of the field's text; null makes and disposes its own.
- `bool autofocus = false`: Whether the field takes focus when first built.
- `FutureOr<Iterable<ExpressiveSelectOption<T>>> Function(String)? search`: Finds the suggestions for what is typed, in place of filtering `options` (ui_core's `RawTagInput.search`).
- `Duration? debounceDuration`: How long typing rests before `search` runs; null runs it at every change.

## Its pieces

`ExpressiveSelectOption<T>(value, label, …)`

- `T value`: What choosing the option reports.
- `String label`: The option's text: the field's text once chosen, what typing matches, and the menu's row unless `labelWidget` is given.
- `Widget? labelWidget`: The menu's row in place of `label`'s text (Material's `DropdownMenuEntry.labelWidget`); a `Text` is drawn in the menu's lettering, any other widget as given.
- `Widget? icon`: A leading glyph in the menu.
- `Widget? supportingText`: A second line under the label in the menu.
- `bool enabled = true`: Whether the option can be chosen.

## Tag a draft

Add Home or Travel to the draft, then remove a label and read the updated list below.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
        ExpressiveMultiSelect<String>(
          labelText: 'Labels',
          options: const [
            ExpressiveSelectOption('Work', 'Work'),
            ExpressiveSelectOption('Home', 'Home'),
            ExpressiveSelectOption('Travel', 'Travel'),
          ],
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

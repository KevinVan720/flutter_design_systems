# Multi-select: `TermTagInput`

A multi-select is a field that holds several answers from a list.

**Use it** for labels, people or other items from a list too long to show.

**Use instead:**

- [`TermCheckboxGroup`](checkbox-group.md) for a few answers that can all be in view.
- [`TermSelect`](select.md) for one answer.
- [`TermChip`](chips.md) for a few filters above a list.

## How it is made

`TermTagInput<T>(…)`

- `required List<T> values`: Labels already on the draft.
- `required ValueChanged<List<T>> onChanged`: Receives the updated collection after an addition or removal.
- `List<T> options = const []`: Labels available to attach.
- `String Function(T)? displayStringForOption`: The text for a value; null: its `toString`.
- `bool Function(T)? isOptionEnabled`: Whether an option can be taken; null: every one.
- `T? Function(String)? onCreate`: Makes a value from text typed that match no option; null: only options become tags.
- `String? labelText`: Names the collection of selected tags.
- `String? hintText`: The dim text while it is empty.
- `String? helperText`: Help under the text.
- `Widget? label`: The label as a widget, in place of `labelText`'s text (see `TermTextField.label`).
- `Widget? hint`: The hint as a widget, in place of `hintText`.
- `Widget? helper`: The help as a widget, in place of `helperText`.
- `int? maxTags`: The most tags it takes.
- `RawOptionSearch<T>? search`: Looks the suggestions up for the text typed, in place of filtering `options`; it may be async.
- `Duration? debounceDuration`: How long the typing rests before `search` runs; null: at every change.
- `String? loadingText`: What the list says while `search` runs.
- `String? searchFailedText`: What the list says when `search` fails.
- `String? retryText`: The row under `searchFailedText` that runs `search` again.
- `String? errorText`: What is wrong, in the frame's bottom line after a `✗`, the frame in the danger colour, as `TermTextField.errorText`.

## Tag a draft

Add Home or Travel to the draft, then remove a label and read the updated list below.

```dart
import 'package:terminal_ui/terminal_ui.dart';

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
        TermTagInput<String>(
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

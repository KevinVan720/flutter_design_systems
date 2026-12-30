# Multi-select: `StudioTagInput`

A multi-select is a field that holds several answers from a list.

**Use it** for labels, people or other items from a list too long to show.

**Use instead:**

- [`StudioCheckboxGroup`](checkbox-group.md) for a few answers that can all be in view.
- [`StudioSelect`](select.md) for one answer.
- [`StudioChip`](chips.md) for a few filters above a list.

## How it is made

`StudioTagInput<T>(…)`

- `required List<T> values`: Labels already on the draft.
- `required ValueChanged<List<T>> onChanged`: Receives the updated collection after an addition or removal.
- `Iterable<T> options = const []`: Labels available to attach.
- `RawOptionSearch<T>? search`: Finds suggestions for the text typed, in place of filtering `options` (a lookup on a server).
- `Duration? debounceDuration`: How long the typing rests before `search` runs; null runs it at once.
- `required String Function(T) labelOf`: Each value's text.
- `Widget Function(BuildContext, T)? optionBuilder`: An option's text in the list, in place of `labelOf`'s (which stays its name for typing and a screen reader): a `Text` in the row's lettering, or any widget.
- `T? Function(String)? onCreate`: Makes a value of typed text; null takes only `options`.
- `String? labelText`: Names the collection of selected tags.
- `String? hintText`: What it says while it holds nothing.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it.
- `Widget? label`: The label as a widget, in `labelText`'s place (the widget wins): a `Text` is printed as the label is, any other widget as given.
- `Widget? hint`: The hint as a widget, in `hintText`'s place (the widget wins).
- `Widget? helper`: The note under it as a widget, in `helperText`'s place (the widget wins).
- `Widget? error`: What is wrong as a widget, in `errorText`'s place (the widget wins); it marks the field invalid.
- `int? maxTags`: The most values it takes.
- `bool enabled = true`: Whether it can be used.
- `bool Function(T)? isOptionEnabled`: Whether `option` may be taken.
- `String? removeLabel`: A plate's cross's name, before the plate's text ("Remove Interviews"); when null, the localized `RawWidgetsLocalizations.tagInputDeleteLabel` ("Remove").

## Tag a draft

Add Home or Travel to the draft, then remove a label and read the updated list below.

```dart
import 'package:studio_ui/studio_ui.dart';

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
        StudioTagInput<String>(
          labelText: 'Labels',
          options: const ['Work', 'Home', 'Travel'],
          values: labels,
          labelOf: (name) => name,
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

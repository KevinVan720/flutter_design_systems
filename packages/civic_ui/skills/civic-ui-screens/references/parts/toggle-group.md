# Toggle group: `CivicToggleGroup`

A toggle group is a row of buttons that stay pressed to show what is on.

**Use it** for a few options of a view, one or several of them on.

**Use instead:**

- [`CivicSegmentedControl`](segmented-control.md) when exactly one is always on.
- [`CivicButtonGroup`](button-group.md) for actions, which don’t stay on.
- [`CivicCheckboxGroup`](checkbox-group.md) for an answer in a form.

## How it is made

`CivicToggleGroup<T>(…)`

- `required List<CivicSegment<T>> segments`: The options, each with its value and label.
- `required Set<T> selected`: The options turned on.
- `required ValueChanged<Set<T>>? onSelectionChanged`: Receives the options turned on after a press.
- `String? labelText`: Asks the question.
- `String? helperText`: The help text under it.
- `String? errorText`: What to fix; null while the choice is fine.
- `bool isQuestion = false`: Whether the label is a question of its own on a page that asks a few (Which days suit you?): it stands at a fieldset's legend size, as a question's does; else in the body's weight, as every field's label.
- `bool emptySelectionAllowed = true`: Whether every option can be turned off.

## Its pieces

`CivicSegment<T>(…)`

- `required T value`: What choosing it gives the group.
- `required String label`: Its text.
- `Widget? labelWidget`: What stands in place of `label`'s words (a label with a count, words in two styles); null shows `label`, which stays its name to a screen reader.
- `Widget? icon`: A glyph before the text.
- `bool enabled = true`: Whether it can be chosen.
- `String? semanticLabel`: What a screen reader says for it where its text says less ("Small" for "S"); null says `label`.

## Choose a layout

Switch between List and Grid. The caption names the active layout.

```dart
import 'package:civic_ui/civic_ui.dart';

class ChooseLayout extends StatefulWidget {
  const ChooseLayout({super.key});
  @override
  State<ChooseLayout> createState() => _ChooseLayoutState();
}

class _ChooseLayoutState extends State<ChooseLayout> {
  Set<String> layout = {'List'};

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 16,
    children: [
      CivicToggleGroup<String>(
        labelText: 'Layout',
        segments: const [
          CivicSegment(value: 'List', label: 'List'),
          CivicSegment(value: 'Grid', label: 'Grid'),
        ],
        selected: layout,
        emptySelectionAllowed: false,
        // One layout at a time: the option just turned on replaces the other.
        onSelectionChanged: (next) => setState(() {
          final added = next.difference(layout);
          if (added.isNotEmpty) layout = added;
        }),
      ),
      Text('Layout: ${layout.single}'),
    ],
  );
}
```

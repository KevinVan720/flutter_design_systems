# Toggle group: `LedgerToggleGroup`

A toggle group is a row of buttons that stay pressed to show what is on.

**Use it** for a few options of a view, one or several of them on.

**Use instead:**

- [`LedgerSegmentedControl`](segmented-control.md) when exactly one is always on.
- [`LedgerButtonRow`](button-group.md) for actions, which don’t stay on.
- [`LedgerCheckboxGroup`](checkbox-group.md) for an answer in a form.

## How it is made

`LedgerToggleGroup<T>(…)`

- `required List<T> options`: List and Grid, in reading order.
- `required Set<T> selected`: Current layout.
- `required String semanticLabel`: Names the group.
- `required String Function(T) labelOf`: Each value's text.
- `ValueChanged<Set<T>>? onSelectionChanged`: Receives the new selection.
- `bool multiSelectionEnabled = false`: Whether any number may be chosen (each pill a toggle).
- `bool emptySelectionAllowed = false`: Whether one choice may be left with none (a press on the chosen pill clears it).
- `bool Function(T)? isEnabled`: Whether a value can be pressed; null: every one.

## Choose a layout

Switch between List and Grid. The caption names the active layout.

```dart
import 'package:ledger_ui/ledger_ui.dart';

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
    children: [
      LedgerToggleGroup<String>(
        semanticLabel: 'Layout',
        options: const ['List', 'Grid'],
        labelOf: (layout) => layout,
        selected: layout,
        onSelectionChanged: (next) => setState(() => layout = next),
      ),
      const SizedBox(height: 12),
      Text('Layout: ${layout.single}'),
    ],
  );
}
```

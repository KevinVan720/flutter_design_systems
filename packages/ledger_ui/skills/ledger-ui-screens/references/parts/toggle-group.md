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
- `required String Function(T) labelOf`: The label of an option.
- `ValueChanged<Set<T>>? onSelectionChanged`: Receives the new selection.
- `bool multiSelectionEnabled = false`: Whether several can be chosen.
- `bool emptySelectionAllowed = false`: Whether pressing the only chosen one clears it.
- `bool Function(T)? isEnabled`: Whether an option can be chosen; null allows all.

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

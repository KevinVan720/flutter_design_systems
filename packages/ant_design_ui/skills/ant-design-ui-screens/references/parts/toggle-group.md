# Toggle group: `AntRadioGroup.buttons`

A toggle group is a row of buttons that stay pressed to show what is on.

**Use it** for a few options of a view, one or several of them on.

**Use instead:**

- [`AntSegmented`](segmented-control.md) when exactly one is always on.
- [`AntCompact`](button-group.md) for actions, which don’t stay on.
- [`AntCheckboxGroup`](checkbox-group.md) for an answer in a form.

## How it is made

`AntRadioGroup.buttons(…)`

- `required List<T> options`: The choices, in order.
- `required T? groupValue`: The one chosen.
- `required String Function(T) labelOf`: Each choice's words.
- `required ValueChanged<T>? onChanged`: Called with the choice made; null turns the group off.
- `Widget Function(BuildContext, T)? itemBuilder`: Builds the label of an option, instead of `labelOf`.
- `bool Function(T)? isEnabled`: Whether a choice can be made; all can when null.
- `bool solid = false`: Whether the chosen button is blue as a whole.
- `AntSize? size`: How large the buttons are; their form's size when null, and the middle one outside one.
- `bool required = false`: Whether one must be selected.
- `String? labelText`: The label.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text, shown instead of `helperText`; null when there is no error.
- `String? semanticLabel`: What a screen reader calls it; `labelText` when null.

## Choose a layout

Switch between List and Grid. The caption names the active layout.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class ChooseLayout extends StatefulWidget {
  const ChooseLayout({super.key});

  @override
  State<ChooseLayout> createState() => _ChooseLayoutState();
}

class _ChooseLayoutState extends State<ChooseLayout> {
  String layout = 'List';

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      AntRadioGroup<String>.buttons(
        semanticLabel: 'Layout',
        options: const ['List', 'Grid'],
        labelOf: (name) => name,
        groupValue: layout,
        onChanged: (next) => setState(() => layout = next),
      ),
      const SizedBox(height: 12),
      Text('Layout: $layout'),
    ],
  );
}
```

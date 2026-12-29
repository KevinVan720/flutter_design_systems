# Toggle group: `ExpressiveToggleGroup`

A toggle group is a row of buttons that stay pressed to show what is on.

**Use it** for a few options of a view, one or several of them on.

**Use instead:**

- [`ExpressiveSegmentedButton`](segmented-control.md) when exactly one is always on.
- [`ExpressiveButtonGroup`](button-group.md) for actions, which don’t stay on.
- [`ExpressiveCheckboxGroup`](checkbox-group.md) for an answer in a form.

## How it is made

`ExpressiveToggleGroup<T>(…)`

- `required List<ExpressiveButtonSegment<T>> segments`: List and Grid, in reading order.
- `required T? value`: Current layout.
- `required ValueChanged<T>? onChanged`: Receives the new selection.
- `String? label`: Names the group.
- `ExpressiveToggleButtonKind kind = ExpressiveToggleButtonKind.filled`: The segments' toggle-button kind.
- `ExpressiveButtonSize size = ExpressiveButtonSize.small`: The size (`ConnectedButtonGroup*Tokens`).
- `bool showLabels = true`: Whether segments show their labels; icons alone when false.
- `bool selectFollowsFocus = false`: Whether Home and End also choose the segment they focus.

`ExpressiveToggleGroup<T>.multiple(…)`: A toggle group whose segments each toggle on their own, `values` on. Also takes `required Set<T> values`. Without `value`, `selectFollowsFocus`.

## Its pieces

`ExpressiveButtonSegment<T>(value, label, …)`

- `T value`: What choosing the segment selects.
- `Widget label`: The segment's label.
- `Widget? icon`: A leading icon, drawn filled while selected.
- `bool enabled = true`: Whether the segment can be chosen.

`ExpressiveButtonSize`: `extraSmall`, `small`, `medium`, `large`, `extraLarge`

`ExpressiveToggleButtonKind`: `filled`, `elevated`, `tonal`, `outlined`

## Choose a layout

Switch between List and Grid. The caption names the active layout.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
      ExpressiveToggleGroup<String>(
        label: 'Layout',
        segments: const [
          ExpressiveButtonSegment('List', Text('List')),
          ExpressiveButtonSegment('Grid', Text('Grid')),
        ],
        value: layout,
        onChanged: (next) => setState(() => layout = next),
      ),
      const SizedBox(height: 12),
      Text('Layout: $layout'),
    ],
  );
}
```

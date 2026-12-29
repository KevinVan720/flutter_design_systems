# Segmented control: `SketchSegmentedButton`

A segmented control is a row of short options, one of which is always on.

**Use it** for two to five options that take effect at once, such as day, week or month.

**Use instead:**

- [`SketchTabBar`](tabs.md) for sections with content of their own.
- [`SketchRadioGroup`](radio-group.md) for an answer in a form.

## How it is made

`SketchSegmentedButton<T>(…)`

- `required List<SketchSegment<T>> segments`: The segments, in order.
- `required Set<T> selected`: The chosen values.
- `required ValueChanged<Set<T>>? onSelectionChanged`: Called with the new choice; null turns the row off.
- `bool multiSelectionEnabled = false`: Whether several can be chosen.
- `bool emptySelectionAllowed = false`: Whether none may be.
- `bool expand = true`: Whether the segments share the width they are given; when their text don't fit side by side they stack whatever this says.
- `String? semanticLabel`: What a screen reader calls the row.

## Its pieces

`SketchSegment<T>(…)`

- `required T value`: What choosing it chooses.
- `required String label`: Its text.
- `Widget? icon`: A glyph before its text.
- `Widget? badge`: A small count after its text, beside it: a `SketchBadge`, say.
- `String? semanticLabel`: Its name for a screen reader, when its text is not, or not alone: a `badge`'s figure is not heard, so say what it counts here ("Open, 4 tasks").

## Choose a reporting period

Switch between Week and Month. The line below names the period included in the report.

```dart
import 'package:sketch_ui/sketch_ui.dart';

class ChoosePeriod extends StatefulWidget {
  const ChoosePeriod({super.key});
  @override
  State<ChoosePeriod> createState() => _ChoosePeriodState();
}

class _ChoosePeriodState extends State<ChoosePeriod> {
  String period = 'Week';

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SketchSegmentedButton<String>(
          segments: const [
            SketchSegment(value: 'Week', label: 'Week'),
            SketchSegment(value: 'Month', label: 'Month'),
          ],
          semanticLabel: 'Reporting period',
          selected: {period},
          onSelectionChanged: (next) => setState(() => period = next.first),
        ),
        const SizedBox(height: 12),
        Text('Report period: $period'),
      ],
    ),
  );
}
```

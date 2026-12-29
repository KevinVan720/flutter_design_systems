# Segmented control: `ComicSegmentedButton`

A segmented control is a row of short options, one of which is always on.

**Use it** for two to five options that take effect at once, such as day, week or month.

**Use instead:**

- [`ComicTabBar`](tabs.md) for sections with content of their own.
- [`ComicRadioGroup`](radio-group.md) for an answer in a form.
- [`ComicToggleGroup`](toggle-group.md) for options that can be on together.

## How it is made

`ComicSegmentedButton<T>(…)`

- `String? semanticLabel`: Its group's name for a screen reader.
- `required List<ComicButtonSegment<T>> segments`: Available reporting periods in reading order.
- `T? value`: Period currently selected.
- `ValueChanged<T>? onChanged`: Receives the chosen period.
- `double rowSegmentWidth = 104`: Width per segment in an unbounded row; the track's border and inset come out of it.
- `EdgeInsetsGeometry? expandedInsets`: The space kept clear each side when the trough fills the width it is given, as Material's `SegmentedButton.expandedInsets`.

## Its pieces

`ComicButtonSegment<T>(value, label, …)`

- `T value`: Its returned value.
- `String label`: Its visible name.
- `Widget? labelWidget`: The label as a widget, drawn in its place: a `Text` is lettered as the string is; any other widget is laid out as given.
- `Widget? icon`: Optional glyph.
- `String? name`: Accessible name when it differs from the visible label.

## Choose a reporting period

Switch between Week and Month. The line below names the period included in the report.

```dart
import 'package:comic_ui/comic_ui.dart';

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
        ComicSegmentedButton<String>(
          segments: const [
            ComicButtonSegment('Week', 'Week'),
            ComicButtonSegment('Month', 'Month'),
          ],
          semanticLabel: 'Reporting period',
          value: period,
          onChanged: (next) => setState(() => period = next),
        ),
        const SizedBox(height: 12),
        Text('Report period: $period'),
      ],
    ),
  );
}
```

# Rating: `CyberdeckRating`

A rating gives a mark on a short scale, such as one to five stars.

**Use it** for what people think of something, such as a guide or a stay.

**Use instead:**

- [`CyberdeckRadioGroup`](radio-group.md) for answers that have names.
- [`CyberdeckSlider`](slider.md) for a value anywhere between two ends.

## How it is made

`CyberdeckRating(…)`

- `required double value`: Current rating value.
- `required ValueChanged<double>? onChanged`: Called when the rating changes; null disables interaction.
- `int itemCount = 5`: Total number of diamond marks.
- `bool allowHalf = false`: Whether half-step ratings are allowed.
- `bool readOnly = false`: Whether the control is display-only.
- `String? semanticLabel`: Screen-reader label.

## Rate a guide

Choose a rating for the guide and read the score out of five.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

class RateGuide extends StatefulWidget {
  const RateGuide({super.key});
  @override
  State<RateGuide> createState() => _RateGuideState();
}

class _RateGuideState extends State<RateGuide> {
  int score = 3;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      CyberdeckRating(
        semanticLabel: 'Rate the guide',
        value: score.toDouble(),
        onChanged: (next) => setState(() => score = next.round()),
      ),
      const SizedBox(height: 12),
      Text('Rated $score out of 5'),
    ],
  );
}
```

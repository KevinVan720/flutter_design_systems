# Rating: `ApplianceRating`

A rating gives a mark on a short scale, such as one to five stars.

**Use it** for what people think of something, such as a guide or a stay.

**Use instead:**

- [`ApplianceRadio`](radio-group.md) for answers that have names.
- [`ApplianceSlider`](slider.md) for a value anywhere between two ends.

## How it is made

`ApplianceRating(…)`

- `required double value`: The number of stars; one that only shows can have a part of a star.
- `ValueChanged<double>? onChanged`: Called with the number of stars the user chose; null only shows the rating.
- `int count = 5`: The number of all stars.
- `String? semanticLabel`: The name for a screen reader; null says "Rating" in the user's language.
- `double size = 24`: The size of a star.

## Rate a guide

Choose a rating for the guide and read the score out of five.

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
      ApplianceRating(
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

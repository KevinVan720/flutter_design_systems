# Rating: `StreamlineRating`

A rating gives a mark on a short scale, such as one to five stars.

**Use it** for what people think of something, such as a guide or a stay.

**Use instead:**

- [`StreamlineRadioGroup`](radio-group.md) for answers that have names.
- [`StreamlineSlider`](slider.md) for a value anywhere between two ends.

## How it is made

`StreamlineRating(…)`

- `required double value`: The rating: how many jewel lamps are lit.
- `required ValueChanged<double>? onChanged`: Called with each new rating; null disables it.
- `int count = 5`: How many lamps.
- `bool allowHalf = false`: Whether half a lamp can be chosen.
- `bool readOnly = false`: Whether it only shows the rating.
- `double size = 28`: A lamp's size.
- `String? semanticLabel`: What a screen reader calls it.
- `FocusNode? focusNode`: Its focus.
- `bool autofocus = false`: Whether it takes focus when it appears.

## Rate a guide

Choose a rating for the guide and read the score out of five.

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
      StreamlineRating(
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

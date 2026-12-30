# Rating: `BrutalRating`

A rating gives a mark on a short scale, such as one to five stars.

**Use it** for what people think of something, such as a guide or a stay.

**Use instead:**

- [`BrutalRadio`](radio-group.md) for answers that have names.
- [`BrutalSlider`](slider.md) for a value anywhere between two ends.

## How it is made

`BrutalRating(…)`

- `required int value`: The rating, 0 to `max`.
- `required ValueChanged<int>? onChanged`: Called with the new rating; null disables it.
- `int max = 5`: The greatest rating.
- `String? semanticLabel`: The name for a screen reader.

## Rate a guide

Choose a rating for the guide and read the score out of five.

```dart
import 'package:brutal_ui/brutal_ui.dart';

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
      BrutalRating(
        semanticLabel: 'Rate the guide',
        value: score,
        onChanged: (next) => setState(() => score = next),
      ),
      const SizedBox(height: 12),
      Text('Rated $score out of 5'),
    ],
  );
}
```

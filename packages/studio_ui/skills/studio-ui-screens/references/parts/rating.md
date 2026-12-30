# Rating: `StudioRating`

A rating gives a mark on a short scale, such as one to five stars.

**Use it** for what people think of something, such as a guide or a stay.

**Use instead:**

- [`StudioRadioGroup`](radio-group.md) for answers that have names.
- [`StudioFader`](slider.md) for a value anywhere between two ends.

## How it is made

`StudioRating(…)`

- `required int value`: The number of lit stars, from 0 to `max`.
- `required ValueChanged<int>? onChanged`: Called with the new rating; null only shows it.
- `int max = 5`: How many stars there are.
- `String? semanticLabel`: The name for a screen reader.

## Rate a guide

Choose a rating for the guide and read the score out of five.

```dart
import 'package:studio_ui/studio_ui.dart';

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
      StudioRating(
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

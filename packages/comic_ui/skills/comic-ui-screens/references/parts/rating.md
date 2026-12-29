# Rating: `ComicRating`

A rating gives a mark on a short scale, such as one to five stars.

**Use it** for what people think of something, such as a guide or a stay.

**Use instead:**

- [`ComicRadioGroup`](radio-group.md) for answers that have names.
- [`ComicSlider`](slider.md) for a value anywhere between two ends.

## How it is made

`ComicRating(…)`

- `String? semanticLabel`: Names what the reader is rating.
- `required int value`: Score currently shown by the marks.
- `int of = 5`: How many stars there are.
- `ValueChanged<int>? onChanged`: Receives the new score.
- `double size = 28`: A star's size.
- `bool clearable = true`: Pressing the chosen star again clears the score to 0.

## Rate a guide

Choose a rating for the guide and read the score out of five.

```dart
import 'package:comic_ui/comic_ui.dart';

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
      ComicRating(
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

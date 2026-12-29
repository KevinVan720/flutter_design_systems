# Rating: `ClayRating`

A rating gives a mark on a short scale, such as one to five stars.

**Use it** for what people think of something, such as a guide or a stay.

**Use instead:**

- [`ClayRadio`](radio-group.md) for answers that have names.
- [`ClaySlider`](slider.md) for a value anywhere between two ends.

## How it is made

`ClayRating(…)`

- `required double value`: How many stars are given.
- `ValueChanged<double>? onChanged`: A new rating; null turns it off.
- `int itemCount = 5`: How many stars there are.
- `bool allowHalf = false`: Whether half a star can be given.
- `bool readOnly = false`: Whether it only shows a rating.
- `double size = 28`: A star's size; each stands in a finger's square.
- `String? semanticLabel`: What a screen reader calls it.
- `FocusNode? focusNode`

## Rate a guide

Choose a rating for the guide and read the score out of five.

```dart
import 'package:clay_ui/clay_ui.dart';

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
      ClayRating(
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

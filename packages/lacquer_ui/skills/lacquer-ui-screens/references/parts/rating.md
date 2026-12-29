# Rating: `LacquerRating`

A rating gives a mark on a short scale, such as one to five stars.

**Use it** for what people think of something, such as a guide or a stay.

**Use instead:**

- [`LacquerRadio`](radio-group.md) for answers that have names.
- [`LacquerSlider`](slider.md) for a value anywhere between two ends.

## How it is made

`LacquerRating(…)`

- `required double value`: How many stars are given.
- `ValueChanged<double>? onChanged`: Called with a new rating; null turns it off.
- `int itemCount = 5`: How many stars there are.
- `bool allowHalf = false`: Whether half a star can be given.
- `bool readOnly = false`: Whether it only shows a rating.
- `double size = 24`: A star's size; each sits in a finger-sized square.
- `String? semanticLabel`: Its name to a screen reader; null: "Rating".
- `FocusNode? focusNode`: Supplies a focus node owned and disposed by the caller.

## Rate a guide

Choose a rating for the guide and read the score out of five.

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

class RateGuide extends StatefulWidget {
  const RateGuide({super.key});
  @override
  State<RateGuide> createState() => _RateGuideState();
}

class _RateGuideState extends State<RateGuide> {
  double score = 3;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      LacquerRating(
        semanticLabel: 'Rate the guide',
        value: score,
        onChanged: (next) => setState(() => score = next),
      ),
      const SizedBox(height: 12),
      Text('${score.round()} of 5'),
    ],
  );
}
```

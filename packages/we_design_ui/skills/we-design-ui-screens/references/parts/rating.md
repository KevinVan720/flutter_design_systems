# Rating: `WeRating`

A rating gives a mark on a short scale, such as one to five stars.

**Use it** for what people think of something, such as a guide or a stay.

**Use instead:**

- [`WeRadioGroup`](radio-group.md) for answers that have names.
- [`WeSlider`](slider.md) for a value anywhere between two ends.

## How it is made

`WeRating(…)`

- `required double value`: How many stars are filled; a part of one shows too, as in an average.
- `required ValueChanged<double>? onChanged`: Called with the new number; null turns it off.
- `int count = 5`: How many stars there are.
- `bool allowHalf = false`: Whether half a star can be given.
- `bool readOnly = false`: Whether it only shows `value`, as an average does.
- `double size = 24`: How wide a star is.
- `String? semanticLabel`: Its name for a screen reader; "Rating" in the reader's language when null.
- `FocusNode? focusNode`: Its focus; its own when null.
- `bool autofocus = false`: Whether it takes the focus when the page opens.

## Rate a guide

Choose a rating for the guide and read the score out of five.

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
      WeRating(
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

# Rating: `RetroDesktopRating`

A rating gives a mark on a short scale, such as one to five stars.

**Use it** for what people think of something, such as a guide or a stay.

**Use instead:**

- [`RetroDesktopRadioGroup`](radio-group.md) for answers that have names.
- [`RetroDesktopSlider`](slider.md) for a value anywhere between two ends.

## How it is made

`RetroDesktopRating(…)`

- `required String semanticLabel`: Names what the reader is rating.
- `required double value`: Score currently shown by the marks.
- `int max = 5`: The most stars.
- `ValueChanged<int>? onChanged`: Receives the new score.
- `bool enabled = true`: Whether a rating that takes input (`onChanged` set) accepts it now; when false it is drawn as it would be, dimmed.

Used with it: [`RetroDesktopSurface`](page.md).

## Rate a guide

Choose a rating for the guide and read the score out of five.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class RateGuide extends StatefulWidget {
  const RateGuide({super.key});
  @override
  State<RateGuide> createState() => _RateGuideState();
}

class _RateGuideState extends State<RateGuide> {
  int score = 3;

  @override
  Widget build(BuildContext context) => RetroDesktopSurface(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        RetroDesktopRating(
          semanticLabel: 'Rate the guide',
          value: score.toDouble(),
          onChanged: (next) => setState(() => score = next),
        ),
        const SizedBox(height: 12),
        Text('Rated $score out of 5'),
      ],
    ),
  );
}
```

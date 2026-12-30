# Slider: `AntSlider`

A slider sets a value by moving a handle along a track.

**Use it** for a value people judge by its effect, such as sound or brightness.

**Use instead:**

- [`AntInputNumber`](number-field.md) for an exact number.
- [`AntRangeSlider`](range-slider.md) for a lowest and a highest value.
- [`AntDialPicker`](dial-picker.md) for a value people know from a knob, such as the temperature of a room.

## How it is made

`AntSlider(…)`

- `required double value`: Where it stands.
- `required ValueChanged<double>? onChanged`: Called while it is dragged; null turns it off.
- `double min = 0`: Its least value.
- `double max = 100`: Its largest value.
- `int? divisions`: How many steps it has; any value when null.
- `List<AntSliderMark> marks = const []`: Words under some of its values, each with a dot on the line.
- `bool showTicks = false`: Whether each of the `divisions` has a dot on the line.
- `double? fillFrom`: Where the filled part starts; at `min` when null. For a value that goes both ways, such as an exposure, give it the middle.
- `String Function(double)? tooltip`: What the bubble says for a value; the number when null.
- `bool showTooltip = true`: Whether the value is shown above a handle under the pointer or while it is dragged; never on a phone.
- `String? semanticLabel`: What a screen reader calls it.
- `String Function(double)? semanticFormatterCallback`: What a screen reader says for a value; the bubble's words when null.
- `ValueChanged<double>? onChangeStart`: Called when a drag begins.
- `ValueChanged<double>? onChangeEnd`: Called when a drag ends.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `WidgetStatesController? statesController`: The states it shows; null creates a controller.

## Its pieces

`AntSliderMark(value, label)`

- `double value`: The value.
- `String label`: The label.

## Set the volume

Move the thumb and watch the volume readout change in five-point steps.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class SetVolume extends StatefulWidget {
  const SetVolume({super.key});
  @override
  State<SetVolume> createState() => _SetVolumeState();
}

class _SetVolumeState extends State<SetVolume> {
  double volume = 40;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 420),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AntSlider(
          value: volume,
          max: 100,
          divisions: 20,
          semanticLabel: 'Volume',
          tooltip: (volume) => '${volume.round()}%',
          onChanged: (next) => setState(() => volume = next),
        ),
      ],
    ),
  );
}
```

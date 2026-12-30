# Slider: `NothingSlider`

A slider sets a value by moving a handle along a track.

**Use it** for a value people judge by its effect, such as sound or brightness.

**Use instead:**

- [`NothingNumberField`](number-field.md) for an exact number.
- [`NothingRangeSlider`](range-slider.md) for a lowest and a highest value.
- [`NothingDialPicker`](dial-picker.md) for a value people know from a knob, such as the temperature of a room.

## How it is made

`NothingSlider(…)`

- `required double value`: The current value.
- `required ValueChanged<double>? onChanged`: Called with the new value as the knob moves. Null disables the slider.
- `double min = 0`: The lowest value.
- `double max = 1`: The highest value.
- `int? divisions`: The number of steps. Null allows any value.
- `bool stepButtons = true`: Whether minus and plus stand at the ends of a slider with `divisions`.
- `String? decreaseLabel`: The name of the minus button, for a screen reader.
- `String? increaseLabel`: The name of the plus button, for a screen reader.
- `String? label`: The value as text. It shows above the knob while you drag, and a screen reader reads it.
- `String? semanticLabel`: The name of the slider, for a screen reader.
- `String Function(double)? semanticFormatterCallback`: How a screen reader says a value. By default as a percentage.
- `ValueChanged<double>? onChangeStart`: Called when a drag starts.
- `ValueChanged<double>? onChangeEnd`: Called when a drag ends.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `WidgetStatesController? statesController`: Its states, to read or to set.

`NothingSlider.steps(…)`: A row of `divisions` short bars, which are filled up to `value`.

`NothingSlider.thick(…)`: A high bar that is filled up to `value`. Also takes `Widget? icon`. Without `stepButtons`, `decreaseLabel`, `increaseLabel`.

## Set the volume

Move the thumb and watch the volume readout change in five-point steps.

```dart
import 'package:nothing_ui/nothing_ui.dart';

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
        NothingSlider(
          value: volume,
          max: 100,
          divisions: 20,
          semanticLabel: 'Volume',
          label: '${volume.round()}%',
          onChanged: (next) => setState(() => volume = next),
        ),
        const SizedBox(height: 12),
        Text('Volume ${volume.round()}%'),
      ],
    ),
  );
}
```

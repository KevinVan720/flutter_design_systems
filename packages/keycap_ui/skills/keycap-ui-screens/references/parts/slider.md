# Slider: `KeycapSlider`

A slider sets a value by moving a handle along a track.

**Use it** for a value people judge by its effect, such as sound or brightness.

**Use instead:**

- [`KeycapStepper`](number-field.md) for an exact number.
- [`KeycapRangeSlider`](range-slider.md) for a lowest and a highest value.
- [`KeycapDialPicker`](dial-picker.md) for a value people know from a knob, such as the temperature of a room.

## How it is made

`KeycapSlider(…)`

- `required double value`: Where the key is.
- `required ValueChanged<double>? onChanged`: Called as it moves; null turns the slider off.
- `double min = 0`: The least value.
- `double max = 1`: The most.
- `int? divisions`: How many steps the track has; smooth when null.
- `String? semanticLabel`: Its name, for a screen reader.
- `String Function(double)? valueText`: The value as text, for a screen reader ("16 pt").
- `ValueChanged<double>? onChangeStart`: Called as a drag starts.
- `ValueChanged<double>? onChangeEnd`: Called as it ends.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `MouseCursor? mouseCursor`: The cursor over the track and the cap; a `WidgetStateMouseCursor` resolves per state (disabled, dragged), as material_ui's `Slider` resolves its own.

## Set the volume

Move the thumb and watch the volume readout change in five-point steps.

```dart
import 'package:keycap_ui/keycap_ui.dart';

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
        KeycapSlider(
          value: volume,
          max: 100,
          divisions: 20,
          semanticLabel: 'Volume',
          valueText: (v) => '${v.round()}%',
          onChanged: (next) => setState(() => volume = next),
        ),
        const SizedBox(height: 12),
        Text('Volume ${volume.round()}%'),
      ],
    ),
  );
}
```

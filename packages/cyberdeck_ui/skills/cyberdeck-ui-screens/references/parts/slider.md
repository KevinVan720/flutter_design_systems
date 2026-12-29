# Slider: `CyberdeckSlider`

A slider sets a value by moving a handle along a track.

**Use it** for a value people judge by its effect, such as sound or brightness.

**Use instead:**

- [`CyberdeckNumberField`](number-field.md) for an exact number.
- [`CyberdeckRangeSlider`](range-slider.md) for a lowest and a highest value.
- [`CyberdeckDialPicker`](dial-picker.md) for a value people know from a knob, such as the temperature of a room.

## How it is made

`CyberdeckSlider(…)`

- `required double value`: Where the thumb is.
- `required ValueChanged<double>? onChanged`: Called as it moves; null turns the slider off.
- `double min = 0`: The least value.
- `double max = 1`: The most.
- `int? divisions`: How many steps it moves in; null for any value.
- `String? semanticLabel`: What a screen reader calls it.
- `String Function(double)? valueText`: The value as a screen reader says it.
- `ValueChanged<double>? onChangeStart`: Called when a drag starts.
- `ValueChanged<double>? onChangeEnd`: Called when a drag ends.
- `FocusNode? focusNode`: Its focus node.
- `bool autofocus = false`: Whether it takes focus when it first appears.
- `Widget? label`: The value as it shows over the thumb while the thumb is held (dragged or pressed), as Material's `Slider.label`: a plate of the fill text colour, any widget, set in the read-out surface.
- `MouseCursor? mouseCursor`: The cursor over the track and the thumb; a `WidgetStateMouseCursor` resolves per state (disabled, dragged), as material_ui's `Slider` resolves its own.

## Set the volume

Move the thumb and watch the volume readout change in five-point steps.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
        CyberdeckSlider(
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

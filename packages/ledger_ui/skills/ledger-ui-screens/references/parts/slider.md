# Slider: `LedgerSlider`

A slider sets a value by moving a handle along a track.

**Use it** for a value people judge by its effect, such as sound or brightness.

**Use instead:**

- [`LedgerStepper`](number-field.md) for an exact number.
- [`LedgerRangeSlider`](range-slider.md) for a lowest and a highest value.
- [`LedgerDialPicker`](dial-picker.md) for a value people know from a knob, such as the temperature of a room.

## How it is made

`LedgerSlider(…)`

- `required Widget label`: Names the volume control.
- `required double value`: Current volume on the track.
- `ValueChanged<double>? onChanged`: Receives the new volume.
- `ValueChanged<double>? onChangeEnd`: Called with the value when a drag or a key press is over.
- `double min = 0`: The least value.
- `double max = 1`: Highest volume the thumb can reach.
- `int? divisions`: Number of equal intervals on the track.
- `String Function(double)? format`: How a value's figure prints, in the line and to a screen reader.
- `String? unit`: The word after the figure ("pages"), spoken with every value.
- `bool showLabel = true`: Whether `label` is shown.
- `FocusNode? focusNode`
- `bool autofocus = false`
- `MouseCursor? mouseCursor`: The mouse cursor; null is a pointing hand on the line, and a grabbing one on the thumb.

## Set the volume

Move the thumb and watch the volume readout change in five-point steps.

```dart
import 'package:ledger_ui/ledger_ui.dart';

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
        LedgerSlider(
          value: volume,
          max: 100,
          divisions: 20,
          label: Text('Volume'),
          onChanged: (next) => setState(() => volume = next),
        ),
        const SizedBox(height: 12),
        Text('Volume ${volume.round()}%'),
      ],
    ),
  );
}
```

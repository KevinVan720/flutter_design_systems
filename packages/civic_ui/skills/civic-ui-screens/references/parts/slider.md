# Slider: `CivicSlider`

A slider sets a value by moving a handle along a track.

**Use it** for a value people judge by its effect, such as sound or brightness.

**Use instead:**

- [`CivicNumberField`](number-field.md) for an exact number.
- [`CivicRangeSlider`](range-slider.md) for a lowest and a highest value.
- [`CivicDialPicker`](dial-picker.md) for a value people know from a knob, such as the temperature of a room.

## How it is made

`CivicSlider(…)`

- `required double value`: The value.
- `required ValueChanged<double>? onChanged`: Receives the value as it moves.
- `double min = 0`: The track’s start.
- `double max = 1`: The track’s end.
- `int? divisions`: How many steps the track has.
- `String? labelText`: Asks for the value.
- `String? helperText`: The help text under it.
- `String? errorText`: What to fix; null while the value is fine.
- `bool isQuestion = false`: Whether the label is a question of its own on a page that asks a few (How much do you read a week?): it stands at a fieldset's legend size, as a question's does; else in the body's weight, as every field's label.
- `String Function(double)? valueLabel`: Says the value as text, over the track and to a screen reader.
- `bool showLimits = true`: Whether the least and greatest values stand under the track's ends.
- `ValueChanged<double>? onChangeStart`: Called as a change begins (a press, a drag, a key).
- `ValueChanged<double>? onChangeEnd`: Called as a change ends.
- `FocusNode? focusNode`
- `bool autofocus = false`
- `MouseCursor? mouseCursor`: The cursor over the track and the thumb; a `WidgetStateMouseCursor` resolves per state (disabled, dragged), as material_ui's `Slider` resolves its own.

## Set the volume

Move the thumb and watch the volume readout change in five-point steps.

```dart
import 'package:civic_ui/civic_ui.dart';

class SetVolume extends StatefulWidget {
  const SetVolume({super.key});
  @override
  State<SetVolume> createState() => _SetVolumeState();
}

class _SetVolumeState extends State<SetVolume> {
  double volume = 50;

  @override
  Widget build(BuildContext context) => CivicSlider(
    labelText: 'Volume',
    value: volume,
    max: 100,
    divisions: 20,
    valueLabel: (v) => 'Volume ${v.round()}%',
    onChanged: (next) => setState(() => volume = next),
  );
}
```

# Ruler picker: `HologramRulerPicker`

A ruler picker sets a number by sliding a scale under a fixed mark, as on a tape measure.

**Use it** for a long range with small steps, such as a weight or a length.

**Use instead:**

- [`HologramSlider`](slider.md) for a short range, or a rough value.
- [`HologramNumberField`](number-field.md) for a number people know and type.

## How it is made

`HologramRulerPicker(…)`

- `required double value`: The picked value.
- `required ValueChanged<double>? onChanged`: Called with the value as it moves; null turns it off.
- `double min = 0`: The least value.
- `double max = 100`: The greatest value.
- `double step = 1`: The step between ticks.
- `int majorEvery = 10`: How many steps between long ticks.
- `String Function(double, RawWidgetsLocalizations)? format`: How a value is written; null: the locale's decimal.
- `String? semanticLabel`: What a screen reader calls it.
- `ValueChanged<double>? onChangeStart`: Called when a drag starts.
- `ValueChanged<double>? onChangeEnd`: Called when a drag ends.

## Set your weight

The scale starts at 68 kg. Drag it, or fling it and let it settle on a whole kilogram. With the picker focused, arrow keys move one kilogram and Page Up and Page Down ten.

```dart
import 'package:hologram_ui/hologram_ui.dart';

class SetWeight extends StatefulWidget {
  const SetWeight({super.key});

  @override
  State<SetWeight> createState() => _SetWeightState();
}

class _SetWeightState extends State<SetWeight> {
  double _kg = 68;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: HologramRulerPicker(
      value: _kg,
      min: 30,
      max: 200,
      semanticLabel: 'Weight',
      format: (kg, words) => '${words.formatDecimal(kg)} kg',
      onChanged: (kg) => setState(() => _kg = kg),
    ),
  );
}
```

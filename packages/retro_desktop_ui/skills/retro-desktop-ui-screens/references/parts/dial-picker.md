# Dial picker: `RetroDesktopDialPicker`

A dial picker sets a number by turning a knob, as on a thermostat.

**Use it** where people know the value from a real dial, such as the temperature of a room.

**Use instead:**

- [`RetroDesktopSlider`](slider.md) where a flat, wide control fits better.
- [`RetroDesktopNumberField`](number-field.md) for a number people know and type.
- [`RetroDesktopGauge`](gauge.md) for a reading people can’t change.

## How it is made

`RetroDesktopDialPicker(…)`

- `required double value`: The temperature: 21.
- `required ValueChanged<double>? onChanged`: Called as a press, a drag or a key moves it.
- `double min = 0`: The scale's least value.
- `double max = 100`: The scale's greatest value.
- `double step = 1`: The step it snaps to: half a degree.
- `double? pageStep`: The step of Page Up and Page Down.
- `String? label`: Its name, under the value: Thermostat.
- `RawChartValueFormat? valueFormat`: How the value is written: suffix ' °C', one decimal.
- `int tickCount = 5`: How many labelled ticks stand round the scale, its ends included.
- `double size = 180`: The dial's width.
- `String? semanticLabel`: The name for a screen reader; null uses `label`.
- `ValueChanged<double>? onChangeStart`: Called with the value when a drag or a key starts to move it.
- `ValueChanged<double>? onChangeEnd`: Called with the value when a move ends.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

Used with it: [`RetroDesktopSurface`](page.md).

## Set the thermostat

The thermostat is at 21 °C. Press anywhere on the dial, or drag round it, to point it at a new temperature; it snaps to half a degree.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class SetTemperature extends StatefulWidget {
  const SetTemperature({super.key});

  @override
  State<SetTemperature> createState() => _SetTemperatureState();
}

class _SetTemperatureState extends State<SetTemperature> {
  double celsius = 21;

  @override
  Widget build(BuildContext context) => RetroDesktopSurface(
    child: RetroDesktopDialPicker(
      value: celsius,
      min: 10,
      max: 30,
      step: .5,
      label: 'Thermostat',
      valueFormat: const RawChartValueFormat(suffix: ' °C', fractionDigits: 1),
      onChanged: (next) => setState(() => celsius = next),
    ),
  );
}
```

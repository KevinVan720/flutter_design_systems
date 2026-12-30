# Gauge: `ComicGauge`

A gauge shows one reading between a lowest and a highest value, as on a dial.

**Use it** for a reading people check at a glance, such as the load of a server.

**Use instead:**

- [`ComicMeter`](meter.md) for a small bar in a row or a card.
- [`ComicDialPicker`](dial-picker.md) for a value people set.
- [`ComicCircularProgressIndicator`](circular-progress.md) for a task that is running.

## How it is made

`ComicGauge(…)`

- `required double value`: The reading, held between min and max: 72.
- `double min = 0`: The scale's least value.
- `double max = 1`: The scale's greatest value.
- `double? low`: Where the low zone ends; null: none.
- `double? high`: Where the high zone starts; null: none.
- `double? optimum`: The best value, which sets which zone is good; null: the middle.
- `String? label`: What it reads, under the reading: Storage. A screen reader hears it as the name.
- `RawChartValueFormat? valueFormat`: How the reading and the scale's ends are written: suffix ' GB'.
- `String? semanticLabel`: The name for a screen reader; null uses `label`.
- `String? semanticValue`: What a screen reader hears in place of the reading.
- `double size = 168`: The gauge's width. A band round at both ends, inked as Comic's bars: the track the bar's, the part up to the reading in the bar's fill and dots, an ink line where the fill ends, the whole band outlined in ink.

Used with it: [`ComicButton`](button.md).

## Check storage use

72 GB of 100 GB is in use. The dial is fine below 60 GB, a warning between 60 and 85 GB, and full above 85 GB. Free some space and the reading falls back into the fine zone.

```dart
import 'package:comic_ui/comic_ui.dart';

class CheckStorage extends StatefulWidget {
  const CheckStorage({super.key});

  @override
  State<CheckStorage> createState() => _CheckStorageState();
}

class _CheckStorageState extends State<CheckStorage> {
  double _used = 72;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 16,
    children: [
      ComicGauge(
        value: _used,
        max: 100,
        // Fine below 60 GB, a warning to 85 GB, full above it.
        low: 60,
        high: 85,
        optimum: 0,
        label: 'Storage',
        valueFormat: const RawChartValueFormat(suffix: ' GB'),
      ),
      ComicButton(
        onPressed: () => setState(() => _used = _used > 60 ? 52 : 72),
        child: Text(_used > 60 ? 'Free 20 GB' : 'Undo'),
      ),
    ],
  );
}
```

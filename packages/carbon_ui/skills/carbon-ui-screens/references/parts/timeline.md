# Timeline: `CarbonTimeline`

A timeline lists events in the order they happened.

**Use it** for what happened and when, such as the journey of a parcel.

**Use instead:**

- [`CarbonStepProgress`](step-progress.md) for the steps of a task still to be done.
- [`CarbonLineChart`](line-chart.md) for a value that changes over time.

## How it is made

`CarbonTimeline(…)`

- `required List<CarbonTimelineEntry> entries`: Its entries.

## Its pieces

`CarbonTimelineEntry(…)`

- `required String title`: What happened.
- `String? time`: When, as the app writes it.
- `String? body`: More words under it.
- `bool done = true`: Whether it has happened: a filled square; to come, a hollow one.
- `Widget? mark`: A mark of your own on the line in the square's place, such as a `CarbonWorkMark`; null: the square, by `done`.

Used with it: [`CarbonButton`](button.md).

## Track a parcel

Read the packing event, then record delivery. A second dated entry appears. Reset the example to return to the first event.

```dart
import 'package:carbon_ui/carbon_ui.dart';

class TrackParcel extends StatefulWidget {
  const TrackParcel({super.key});
  @override
  State<TrackParcel> createState() => _TrackParcelState();
}

class _TrackParcelState extends State<TrackParcel> {
  bool delivered = false;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CarbonTimeline(
            entries: [
              const CarbonTimelineEntry(title: 'Packed', time: '10 am'),
              if (delivered)
                const CarbonTimelineEntry(title: 'Delivered', time: '2 pm'),
            ],
          ),
          const SizedBox(height: 12),
          CarbonButton(
            onPressed: () => setState(() => delivered = !delivered),
            child: Text(delivered ? 'Reset' : 'Record delivery'),
          ),
        ],
      ),
    ),
  );
}
```

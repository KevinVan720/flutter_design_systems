# Timeline: `SketchTimeline`

A timeline lists events in the order they happened.

**Use it** for what happened and when, such as the journey of a parcel.

**Use instead:**

- [`SketchStepProgress`](step-progress.md) for the steps of a task still to be done.
- [`SketchLineChart`](line-chart.md) for a value that changes over time.

## How it is made

`SketchTimeline(…)`

- `required List<SketchTimelineEntry> entries`: Its entries.

## Its pieces

`SketchTimelineEntry(…)`

- `required String title`: What happened.
- `String? time`: When, as the app writes it.
- `String? body`: More text under it.
- `bool done = true`: Whether it has happened: an inked dot; to come, a pencil ring.
- `Widget? mark`: A small mark in the dot's place, 20 across at the reader's normal text size: a `SketchWorkMark`.

Used with it: [`SketchButton`](button.md).

## Track a parcel

Read the packing event, then record delivery. A second dated entry appears. Reset the example to return to the first event.

```dart
import 'package:sketch_ui/sketch_ui.dart';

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
          SketchTimeline(
            entries: [
              const SketchTimelineEntry(title: 'Packed', time: '10 am'),
              if (delivered)
                const SketchTimelineEntry(title: 'Delivered', time: '2 pm'),
            ],
          ),
          const SizedBox(height: 12),
          SketchButton(
            onPressed: () => setState(() => delivered = !delivered),
            child: Text(delivered ? 'Reset' : 'Record delivery'),
          ),
        ],
      ),
    ),
  );
}
```

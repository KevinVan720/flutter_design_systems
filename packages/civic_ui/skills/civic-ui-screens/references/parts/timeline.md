# Timeline: `CivicTimeline`

A timeline lists events in the order they happened.

**Use it** for what happened and when, such as the journey of a parcel.

**Use instead:**

- [`CivicStepIndicator`](step-progress.md) for the steps of a task still to be done.
- [`CivicLineChart`](line-chart.md) for a value that changes over time.

## How it is made

`CivicTimeline(…)`

- `required List<CivicTimelineEntry> entries`: The events, newest first.

## Its pieces

`CivicTimelineEntry(…)`

- `required String title`: What happened: Application received, Permit approved.
- `required String date`: When, in words: 3 November 2026, 10:42am.
- `Widget? child`: What more there is to say or do.
- `Widget? mark`: A mark of your own on the line in the dot's place, such as a `CivicWorkMark`; null: the dot.

Used with it: [`CivicButton`](button.md).

## Track a parcel

Read the packing event, then record delivery. A second dated entry appears. Reset the example to return to the first event.

```dart
import 'package:civic_ui/civic_ui.dart';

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
          CivicTimeline(
            entries: [
              const CivicTimelineEntry(title: 'Packed', date: '10 am'),
              if (delivered)
                const CivicTimelineEntry(title: 'Delivered', date: '2 pm'),
            ],
          ),
          const SizedBox(height: 12),
          CivicButton(
            onPressed: () => setState(() => delivered = !delivered),
            child: Text(delivered ? 'Reset' : 'Record delivery'),
          ),
        ],
      ),
    ),
  );
}
```

# Timeline: `StreamlineTimeline`

A timeline lists events in the order they happened.

**Use it** for what happened and when, such as the journey of a parcel.

**Use instead:**

- [`StreamlineStepProgress`](step-progress.md) for the steps of a task still to be done.
- [`StreamlineLineChart`](line-chart.md) for a value that changes over time.

## How it is made

`StreamlineTimeline(…)`

- `required List<StreamlineTimelineEntry> entries`: The entries.

## Its pieces

`StreamlineTimelineEntry(…)`

- `required String title`: What happened.
- `String? subtitle`: A line under it.
- `String? time`: When, as words ("09:40", "Yesterday").
- `StreamlineTimelineStatus status = StreamlineTimelineStatus.done`: Where it stands.
- `Widget? child`: More under it: a card, a key.
- `Widget? mark`: A small mark in the lamp's place, 20 across at the reader's normal text size: a `StreamlineWorkMark`.

Used with it: [`StreamlineButton`](button.md).

## Track a parcel

Read the packing event, then record delivery. A second dated entry appears. Reset the example to return to the first event.

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
          StreamlineTimeline(
            entries: [
              const StreamlineTimelineEntry(title: 'Packed', time: '10 am'),
              if (delivered)
                const StreamlineTimelineEntry(title: 'Delivered', time: '2 pm'),
            ],
          ),
          const SizedBox(height: 12),
          StreamlineButton(
            onPressed: () => setState(() => delivered = !delivered),
            child: Text(delivered ? 'Reset' : 'Record delivery'),
          ),
        ],
      ),
    ),
  );
}
```

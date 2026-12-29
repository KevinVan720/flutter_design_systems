# Timeline: `PolariscopeTimeline`

A timeline lists events in the order they happened.

**Use it** for what happened and when, such as the journey of a parcel.

**Use instead:**

- [`PolariscopeStepProgress`](step-progress.md) for the steps of a task still to be done.
- [`PolariscopeLineChart`](line-chart.md) for a value that changes over time.

## How it is made

`PolariscopeTimeline(…)`

- `required List<PolariscopeTimelineEntry> entries`: The entries.

## Its pieces

`PolariscopeTimelineEntry(…)`

- `required String title`: What happened.
- `String? subtitle`: A line under it.
- `String? time`: When, as words ("09:40", "Yesterday"): at the title's end, or under the title where both do not fit on its line.
- `PolariscopeTimelineStatus status = PolariscopeTimelineStatus.done`: Where it stands.
- `Widget? child`: More under it (a card, a note).
- `Widget? mark`: A small mark in the marker's place, 20 across at the reader's normal text size: a `PolariscopeWorkMark`.

Used with it: [`PolariscopeButton`](button.md).

## Track a parcel

Read the packing event, then record delivery. A second dated entry appears. Reset the example to return to the first event.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
          PolariscopeTimeline(
            entries: [
              const PolariscopeTimelineEntry(title: 'Packed', time: '10 am'),
              if (delivered)
                const PolariscopeTimelineEntry(
                  title: 'Delivered',
                  time: '2 pm',
                ),
            ],
          ),
          const SizedBox(height: 12),
          PolariscopeButton(
            onPressed: () => setState(() => delivered = !delivered),
            child: Text(delivered ? 'Reset' : 'Record delivery'),
          ),
        ],
      ),
    ),
  );
}
```

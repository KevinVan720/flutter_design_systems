# Timeline: `ApplianceTimeline`

A timeline lists events in the order they happened.

**Use it** for what happened and when, such as the journey of a parcel.

**Use instead:**

- [`ApplianceStepProgress`](step-progress.md) for the steps of a task still to be done.
- [`ApplianceLineChart`](line-chart.md) for a value that changes over time.

## How it is made

`ApplianceTimeline(…)`

- `required List<ApplianceTimelineEntry> entries`: The entries.

## Its pieces

`ApplianceTimelineEntry(…)`

- `required Widget title`: Its heading: a `Text` in Appliance's print, or any widget as given.
- `Widget? detail`: A line under it.
- `Widget? time`: When ("Mon 16 Nov, 09:40"), set at the heading's end.
- `ApplianceTimelineState state = ApplianceTimelineState.done`: Where it stands.
- `Widget? mark`: A small mark on the rail in the ring's place, 20 across at the reader's normal text size: an `ApplianceWorkMark`.

Used with it: [`ApplianceButton`](button.md).

## Track a parcel

Read the packing event, then record delivery. A second dated entry appears. Reset the example to return to the first event.

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
          ApplianceTimeline(
            entries: [
              const ApplianceTimelineEntry(
                title: Text('Packed'),
                time: Text('10 am'),
              ),
              if (delivered)
                const ApplianceTimelineEntry(
                  title: Text('Delivered'),
                  time: Text('2 pm'),
                ),
            ],
          ),
          const SizedBox(height: 12),
          ApplianceButton(
            child: Text(delivered ? 'Reset' : 'Record delivery'),
            onPressed: () => setState(() => delivered = !delivered),
          ),
        ],
      ),
    ),
  );
}
```

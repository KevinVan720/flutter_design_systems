# Timeline: `LacquerTimeline`

A timeline lists events in the order they happened.

**Use it** for what happened and when, such as the journey of a parcel.

**Use instead:**

- [`LacquerStepProgress`](step-progress.md) for the steps of a task still to be done.
- [`LacquerLineChart`](line-chart.md) for a value that changes over time.

## How it is made

`LacquerTimeline(…)`

- `required List<LacquerTimelineEntry> entries`: The moments.

## Its pieces

`LacquerTimelineEntry(…)`

- `required Widget title`: What happened.
- `Widget? time`: When, in the reader's text ("Nov 23").
- `Widget? body`: More about it.
- `bool done = true`: Whether it has happened: a solid brass lozenge, or an outlined one.
- `Widget? mark`: A small mark in the lozenge's place, 20 across at the reader's normal text size: a `LacquerWorkMark`.

Used with it: [`LacquerButton`](button.md).

## Track a parcel

Read the packing event, then record delivery. A second dated entry appears. Reset the example to return to the first event.

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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
          LacquerTimeline(
            entries: [
              const LacquerTimelineEntry(
                title: Text('Packed'),
                time: Text('10 am'),
              ),
              if (delivered)
                const LacquerTimelineEntry(
                  title: Text('Delivered'),
                  time: Text('2 pm'),
                ),
            ],
          ),
          const SizedBox(height: 12),
          LacquerButton(
            onPressed: () => setState(() => delivered = !delivered),
            child: Text(delivered ? 'Reset' : 'Record delivery'),
          ),
        ],
      ),
    ),
  );
}
```

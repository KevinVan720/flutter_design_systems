# Timeline: `ClayTimeline`

A timeline lists events in the order they happened.

**Use it** for what happened and when, such as the journey of a parcel.

**Use instead:**

- [`ClayStepProgress`](step-progress.md) for the steps of a task still to be done.
- [`ClayLineChart`](line-chart.md) for a value that changes over time.

## How it is made

`ClayTimeline(…)`

- `required List<ClayTimelineEntry> entries`: The events.

## Its pieces

`ClayTimelineEntry(…)`

- `required Widget title`: What happened.
- `Widget? time`: When, in the reader's words.
- `Widget? body`: More about it.
- `bool done = true`: Whether it has happened: a coral ball; else a cup still to fill.
- `Widget? mark`: A small mark in the ball's place, 20 across at the reader's normal text size: a `ClayWorkMark`.

Used with it: [`ClayButton`](button.md).

## Track a parcel

Read the packing event, then record delivery. A second dated entry appears. Reset the example to return to the first event.

```dart
import 'package:clay_ui/clay_ui.dart';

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
          ClayTimeline(
            entries: [
              const ClayTimelineEntry(
                title: Text('Packed'),
                time: Text('10 am'),
                done: true,
              ),
              if (delivered)
                const ClayTimelineEntry(
                  title: Text('Delivered'),
                  time: Text('2 pm'),
                  done: true,
                ),
            ],
          ),
          const SizedBox(height: 12),
          ClayButton(
            child: Text(delivered ? 'Reset' : 'Record delivery'),
            onPressed: () => setState(() => delivered = !delivered),
          ),
        ],
      ),
    ),
  );
}
```

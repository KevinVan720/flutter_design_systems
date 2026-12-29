# Timeline: `NeumorphicTimeline`

A timeline lists events in the order they happened.

**Use it** for what happened and when, such as the journey of a parcel.

**Use instead:**

- [`NeumorphicStepProgress`](step-progress.md) for the steps of a task still to be done.
- [`NeumorphicLineChart`](line-chart.md) for a value that changes over time.

## How it is made

`NeumorphicTimeline(…)`

- `required List<NeumorphicTimelineStop> stops`: The stops, in order.
- `String? semanticLabel`: What a screen reader calls the whole.

## Its pieces

`NeumorphicTimelineStop(…)`

- `required Widget title`: What happened, or happens.
- `Widget? time`: When, as the caller writes it.
- `Widget? body`: A line more under the title.
- `NeumorphicStepStatus state = NeumorphicStepStatus.past`: Behind, current or ahead.
- `Widget? mark`: A small mark in the dot's place, 20 across at the reader's normal text size: a `NeumorphicWorkMark`.

Used with it: [`NeumorphicButton`](button.md).

## Track a parcel

Read the packing event, then record delivery. A second dated entry appears. Reset the example to return to the first event.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
          NeumorphicTimeline(
            stops: [
              const NeumorphicTimelineStop(
                title: Text('Packed'),
                time: Text('10 am'),
              ),
              if (delivered)
                const NeumorphicTimelineStop(
                  title: Text('Delivered'),
                  time: Text('2 pm'),
                ),
            ],
          ),
          const SizedBox(height: 12),
          NeumorphicButton(
            child: Text(delivered ? 'Reset' : 'Record delivery'),
            onPressed: () => setState(() => delivered = !delivered),
          ),
        ],
      ),
    ),
  );
}
```

# Timeline: `AntTimeline`

A timeline lists events in the order they happened.

**Use it** for what happened and when, such as the journey of a parcel.

**Use instead:**

- [`AntSteps`](step-progress.md) for the steps of a task still to be done.
- [`AntLineChart`](line-chart.md) for a value that changes over time.

## How it is made

`AntTimeline(…)`

- `required List<AntTimelineItem> items`: What happens, from the top.

## Its pieces

`AntTimelineItem(…)`

- `required Widget child`: What happens.
- `Widget? label`: When: before the line.
- `AntStatus status = AntStatus.processing`: Its ring's colour: blue, or a status's; grey for a neutral one.
- `Widget? icon`: A sign in place of the ring.
- `bool loading = false`: Whether it goes on now: an arc turns in place of the ring, and the line to it is dotted.
- `String? semanticLabel`: What a screen reader says of its ring or sign.

Used with it: [`AntButton`](icon-button.md).

## Track a parcel

Read the packing event, then record delivery. A second dated entry appears. Reset the example to return to the first event.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
        children: [
          AntTimeline(
            items: [
              const AntTimelineItem(
                label: Text('10 am'),
                child: Text('Packed'),
              ),
              if (delivered)
                const AntTimelineItem(
                  label: Text('2 pm'),
                  child: Text('Delivered'),
                ),
            ],
          ),
          const SizedBox(height: 12),
          AntButton(
            onPressed: () => setState(() => delivered = !delivered),
            child: Text(delivered ? 'Reset' : 'Record delivery'),
          ),
        ],
      ),
    ),
  );
}
```

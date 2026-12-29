# Timeline: `CyberdeckTimeline`

A timeline lists events in the order they happened.

**Use it** for what happened and when, such as the journey of a parcel.

**Use instead:**

- [`CyberdeckStepProgress`](step-progress.md) for the steps of a task still to be done.
- [`CyberdeckLineChart`](line-chart.md) for a value that changes over time.

## How it is made

`CyberdeckTimeline(…)`

- `required List<CyberdeckTimelineItem> items`: Ordered timeline entries.

## Its pieces

`CyberdeckTimelineItem(…)`

- `required Widget title`: Event heading: a `Text` is set in the strong body style; any other widget is laid out as given.
- `Widget? time`: Optional timestamp, in the monospace surface.
- `Widget? detail`: Optional supporting body line.
- `bool active = false`: Highlights the node diamond in the fill text colour.
- `Widget? mark`: A small mark on the rail in the diamond's place, 20 across at the reader's normal text size: a `CyberdeckWorkMark`.

Used with it: [`CyberdeckButton`](button.md).

## Track a parcel

Read the packing event, then record delivery. A second dated entry appears. Reset the example to return to the first event.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
          CyberdeckTimeline(
            items: [
              CyberdeckTimelineItem(
                title: Text('Packed'),
                time: Text('10 am'),
                active: !delivered,
              ),
              if (delivered)
                const CyberdeckTimelineItem(
                  title: Text('Delivered'),
                  time: Text('2 pm'),
                  active: true,
                ),
            ],
          ),
          const SizedBox(height: 12),
          CyberdeckButton(
            onPressed: () => setState(() => delivered = !delivered),
            child: Text(delivered ? 'Reset' : 'Record delivery'),
          ),
        ],
      ),
    ),
  );
}
```

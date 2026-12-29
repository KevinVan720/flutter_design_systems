# Timeline: `ExpressiveTimeline`

A timeline lists events in the order they happened.

**Use it** for what happened and when, such as the journey of a parcel.

**Use instead:**

- [`ExpressiveStepProgress`](step-progress.md) for the steps of a task still to be done.
- [`ExpressiveLineChart`](line-chart.md) for a value that changes over time.

## How it is made

`ExpressiveTimeline(…)`

- `required List<ExpressiveTimelineEntry> entries`: What happened, in the order it is read.
- `int? currentStep`: The index of the entry that is current, if any.

## Its pieces

`ExpressiveTimelineEntry(…)`

- `required Widget title`: What happened, in `titleSmall`.
- `Widget? time`: When, in `labelMedium` `onSurfaceVariant` beside the title.
- `Widget? description`: More about it, in `bodyMedium` `onSurfaceVariant`.
- `Widget? icon`: A glyph in the marker (one of `ExpressiveSymbols`); a dot when null.

Used with it: [`ExpressiveOutlinedButton`](buttons.md).

## Track a parcel

Read the packing event, then record delivery. A second dated entry appears. Reset the example to return to the first event.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
          ExpressiveTimeline(
            entries: [
              const ExpressiveTimelineEntry(
                title: Text('Packed'),
                time: Text('10 am'),
              ),
              if (delivered)
                const ExpressiveTimelineEntry(
                  title: Text('Delivered'),
                  time: Text('2 pm'),
                ),
            ],
          ),
          const SizedBox(height: 12),
          ExpressiveOutlinedButton(
            child: Text(delivered ? 'Reset' : 'Record delivery'),
            onPressed: () => setState(() => delivered = !delivered),
          ),
        ],
      ),
    ),
  );
}
```

# Timeline: `HologramTimeline`

A timeline lists events in the order they happened.

**Use it** for what happened and when, such as the journey of a parcel.

**Use instead:**

- [`HologramStepProgress`](step-progress.md) for the steps of a task still to be done.
- [`HologramLineChart`](line-chart.md) for a value that changes over time.

## How it is made

`HologramTimeline(…)`

- `required List<HologramTimelineEntry> entries`: The events, first to last, each a `HologramTimelineEntry`: a title, a subtitle, a time, a `HologramTimelineStatus` (done, current, upcoming), a tone and more under it.

## Its pieces

`HologramTimelineEntry(…)`

- `required String title`: Its words.
- `String? subtitle`: Words under the title.
- `String? time`: When, at the title's end, or under the title where both do not fit on its line.
- `HologramTimelineStatus status = HologramTimelineStatus.done`: How far it has come.
- `HologramTone? tone`: A status its node speaks in (a failed step, a warning).
- `Widget? child`: More under its words (a card, a picture).
- `Widget? mark`: A small mark in the point's place, 20 across at the reader's normal text size: a `HologramWorkMark`.

`HologramTimelineStatus`: `done`, `current`, `upcoming`

Used with it: [`HologramButton`](button.md).

## Track a parcel

Read the packing event, then record delivery. A second dated entry appears. Reset the example to return to the first event.

```dart
import 'package:hologram_ui/hologram_ui.dart';

class TrackParcel extends StatefulWidget {
  const TrackParcel({super.key});

  @override
  State<TrackParcel> createState() => _TrackParcelState();
}

class _TrackParcelState extends State<TrackParcel> {
  bool delivered = false;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 320),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HologramTimeline(
            entries: [
              HologramTimelineEntry(
                title: 'Packed',
                time: '10 am',
                status: delivered
                    ? HologramTimelineStatus.done
                    : HologramTimelineStatus.current,
              ),
              HologramTimelineEntry(
                title: 'Delivered',
                time: delivered ? '2 pm' : null,
                status: delivered
                    ? HologramTimelineStatus.current
                    : HologramTimelineStatus.upcoming,
              ),
            ],
          ),
          const SizedBox(height: 12),
          HologramButton(
            onPressed: () => setState(() => delivered = !delivered),
            child: Text(delivered ? 'Reset' : 'Record delivery'),
          ),
        ],
      ),
    ),
  );
}
```

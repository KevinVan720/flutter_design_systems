# Timeline: `RetroDesktopTimeline`

A timeline lists events in the order they happened.

**Use it** for what happened and when, such as the journey of a parcel.

**Use instead:**

- [`RetroDesktopStepProgress`](step-progress.md) for the steps of a task still to be done.
- [`RetroDesktopLineChart`](line-chart.md) for a value that changes over time.

## How it is made

`RetroDesktopTimeline(…)`

- `required List<RetroDesktopTimelineEntry> entries`: The steps, first to last.

## Its pieces

`RetroDesktopTimelineEntry(title, …)`

- `String title`: What happened, or will.
- `String? time`: When it happened, or will.
- `String? note`: A line more under it.
- `bool done = false`: Whether it has happened.
- `bool current = false`: Whether it is happening now.
- `Widget? mark`: A small mark on the rule in the box's place, 16 across at the reader's normal text size: a `RetroDesktopWorkMark`.

Used with it: [`RetroDesktopButton`](button.md), [`RetroDesktopSurface`](page.md).

## Track a parcel

Read the packing event, then record delivery. A second dated entry appears. Reset the example to return to the first event.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopSurface(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RetroDesktopTimeline(
              entries: [
                const RetroDesktopTimelineEntry(
                  'Packed',
                  time: '10 am',
                  done: true,
                ),
                if (delivered)
                  const RetroDesktopTimelineEntry(
                    'Delivered',
                    time: '2 pm',
                    done: true,
                  ),
              ],
            ),
            const SizedBox(height: 12),
            RetroDesktopButton(
              Text(delivered ? 'Reset' : 'Record delivery'),
              onPressed: () => setState(() => delivered = !delivered),
            ),
          ],
        ),
      ),
    ),
  );
}
```

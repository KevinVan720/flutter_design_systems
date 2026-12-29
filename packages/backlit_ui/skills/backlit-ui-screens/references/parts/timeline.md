# Timeline: `BacklitTimeline`

A timeline lists events in the order they happened.

**Use it** for what happened and when, such as the journey of a parcel.

**Use instead:**

- [`BacklitStepProgress`](step-progress.md) for the steps of a task still to be done.
- [`BacklitLineChart`](line-chart.md) for a value that changes over time.

## How it is made

`BacklitTimeline(…)`

- `required List<BacklitTimelineEntry> entries`: The entries.

## Its pieces

`BacklitTimelineEntry(…)`

- `required Widget title`: What happens.
- `Widget? time`: When.
- `Widget? details`: More about it.
- `BacklitTimelineStatus status = BacklitTimelineStatus.done`: How far it has come.
- `String? semanticStatus`: How far it has come, in words for a screen reader.
- `Widget? mark`: A mark in place of its `status`'s, at most 24 across at the usual text size, such as a `BacklitWorkMark`.

Used with it: [`BacklitButton`](button.md).

## Track a parcel

Read the packing event, then record delivery. A second dated entry appears. Reset the example to return to the first event.

```dart
import 'package:backlit_ui/backlit_ui.dart';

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
          BacklitTimeline(
            entries: [
              const BacklitTimelineEntry(
                title: Text('Packed'),
                time: Text('10 am'),
              ),
              if (delivered)
                const BacklitTimelineEntry(
                  title: Text('Delivered'),
                  time: Text('2 pm'),
                ),
            ],
          ),
          const SizedBox(height: 12),
          BacklitButton(
            onPressed: () => setState(() => delivered = !delivered),
            child: Text(delivered ? 'Reset' : 'Record delivery'),
          ),
        ],
      ),
    ),
  );
}
```

# Timeline: `HyperTimeline`

A timeline lists events in the order they happened.

**Use it** for what happened and when, such as the journey of a parcel.

**Use instead:**

- [`HyperStepProgress`](step-progress.md) for the steps of a task still to be done.
- [`HyperLineChart`](line-chart.md) for a value that changes over time.

## How it is made

`HyperTimeline(…)`

- `required List<HyperTimelineEntry> entries`: The events, from the top down. Each `HyperTimelineEntry` has a title, and can have a time, details, a status, and a mark of its own such as `HyperWorkMark`.

## Its pieces

`HyperTimelineEntry(…)`

- `required Widget title`: What happens.
- `Widget? time`: When.
- `Widget? details`: More about it.
- `HyperTimelineStatus status = HyperTimelineStatus.done`: How far it has come.
- `Widget? mark`: A mark of its own in place of `status`'s, such as a `HyperWorkMark`: the line makes room for it.
- `String? semanticStatus`: How far it has come, in words for a screen reader; null: what goes on, is still to come or went wrong is said in the app's language, and `mark` speaks for itself; empty: nothing.

Used with it: [`HyperButton`](button.md).

## Track a parcel

Read the packing event, then record delivery. A second dated entry appears. Reset the example to return to the first event.

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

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
          HyperTimeline(
            entries: [
              const HyperTimelineEntry(
                title: Text('Packed'),
                time: Text('10 am'),
              ),
              if (delivered)
                const HyperTimelineEntry(
                  title: Text('Delivered'),
                  time: Text('2 pm'),
                ),
            ],
          ),
          const SizedBox(height: 12),
          HyperButton(
            onPressed: () => setState(() => delivered = !delivered),
            child: Text(delivered ? 'Reset' : 'Record delivery'),
          ),
        ],
      ),
    ),
  );
}
```

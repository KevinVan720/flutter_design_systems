# Timeline: `Fluent2Timeline`

A timeline lists events in the order they happened.

**Use it** for what happened and when, such as the journey of a parcel.

**Use instead:**

- [`Fluent2StepProgress`](step-progress.md) for the steps of a task still to be done.
- [`Fluent2LineChart`](line-chart.md) for a value that changes over time.

## How it is made

`Fluent2Timeline(…)`

- `required List<Fluent2TimelineEntry> entries`: The events, in order.

## Its pieces

`Fluent2TimelineEntry(…)`

- `Widget? titleWidget`: `title` as a widget of the app's own, drawn in its place; `title` still names it (for a screen reader, search and type-ahead).
- `required String title`: What happened.
- `Widget? time`: When, already in words.
- `Widget? body`: More about it.
- `Widget? icon`: Its glyph; null wears its tone's.
- `Fluent2Tone? tone`: What it says it was; null is neutral.
- `Widget? mark`: A mark of your own in the disc's place, such as a `Fluent2StatusGlyph.work`; `icon` and `tone` then show nothing.

Used with it: [`Fluent2Button`](button.md).

## Track a parcel

Read the packing event, then record delivery. A second dated entry appears. Reset the example to return to the first event.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
          Fluent2Timeline(
            entries: [
              const Fluent2TimelineEntry(title: 'Packed', time: Text('10 am')),
              if (delivered)
                const Fluent2TimelineEntry(
                  title: 'Delivered',
                  time: Text('2 pm'),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Fluent2Button(
            onPressed: () => setState(() => delivered = !delivered),
            child: Text(delivered ? 'Reset' : 'Record delivery'),
          ),
        ],
      ),
    ),
  );
}
```

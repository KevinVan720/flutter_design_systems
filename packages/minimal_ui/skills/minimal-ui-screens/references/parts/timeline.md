# Timeline: `MinimalTimeline`

A timeline lists events in the order they happened.

**Use it** for what happened and when, such as the journey of a parcel.

**Use instead:**

- [`MinimalStepProgress`](step-progress.md) for the steps of a task still to be done.
- [`MinimalLineChart`](line-chart.md) for a value that changes over time.

## How it is made

`MinimalTimeline(…)`

- `required List<MinimalActivity> entries`: The entries, in the order they print.
- `Widget? emptyLabel`: What an empty log says, in the faint colour.

## Its pieces

`MinimalActivity(…)`

- `required DateTime at`: When it happened.
- `required String text`: What happened.
- `String? figure`: A figure the event set, printed after `text` in the mono typeface with tabular figures: the `25 Sep` of `set it due 25 Sep`.
- `String? actor`: Who did it, printed first at medium weight: `Ana marked done`.
- `String? detail`: A quiet tail after the event: `note added`.
- `MinimalTone? tone`: A status dot before the event.
- `Widget? mark`: A mark of your own before the event, such as a `MinimalStatusIcon.work`; a screen reader hears it with the entry.
- `String? stamp`: The printed time; null prints `MinimalFormat.stamp` of `at`.
- `VoidCallback? onPressed`: Opens the entry; null leaves it a plain row.
- `FocusNode? focusNode`
- `bool autofocus = false`

Used with it: [`MinimalButton`](button.md).

## Track a parcel

Read the packing event, then record delivery. A second dated entry appears. Reset the example to return to the first event.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
          MinimalTimeline(
            entries: [
              MinimalActivity(
                at: DateTime(2026, 5, 7, 10),
                text: 'Packed',
                stamp: '10 am',
              ),
              if (delivered)
                MinimalActivity(
                  at: DateTime(2026, 5, 7, 14),
                  text: 'Delivered',
                  stamp: '2 pm',
                ),
            ],
          ),
          const SizedBox(height: 12),
          MinimalButton(
            child: Text(delivered ? 'Reset' : 'Record delivery'),
            onPressed: () => setState(() => delivered = !delivered),
          ),
        ],
      ),
    ),
  );
}
```

# Timeline: `LedgerTimeline`

A timeline lists events in the order they happened.

**Use it** for what happened and when, such as the journey of a parcel.

**Use instead:**

- [`LedgerStepProgress`](step-progress.md) for the steps of a task still to be done.
- [`LedgerMonthLine`](line-chart.md) for a value that changes over time.

## How it is made

`LedgerTimeline(…)`

- `required List<LedgerTimelineEntry> entries`: The entries, oldest first.

## Its pieces

`LedgerTimelineEntry(…)`

- `required String when`: When, as printed (Oct 28 · 9:41).
- `required String title`: What happened.
- `String? note`: The line under it.
- `LedgerTimelineState state = LedgerTimelineState.done`: Done, under way or to come.
- `Widget? mark`: A mark of your own on the rule in the disc's place, such as a `LedgerWorkMark`; a screen reader then hears its words and not the `state`'s.

Used with it: [`LedgerButton`](button.md).

## Track a parcel

Read the packing event, then record delivery. A second dated entry appears. Reset the example to return to the first event.

```dart
import 'package:ledger_ui/ledger_ui.dart';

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
          LedgerTimeline(
            entries: [
              const LedgerTimelineEntry(when: '10 am', title: 'Packed'),
              if (delivered)
                const LedgerTimelineEntry(when: '2 pm', title: 'Delivered'),
            ],
          ),
          const SizedBox(height: 12),
          LedgerButton(
            Text(delivered ? 'Reset' : 'Record delivery'),
            onPressed: () => setState(() => delivered = !delivered),
          ),
        ],
      ),
    ),
  );
}
```

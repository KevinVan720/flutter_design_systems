# Timeline: `WeTimeline`

A timeline lists events in the order they happened.

**Use it** for what happened and when, such as the journey of a parcel.

**Use instead:**

- [`WeStepProgress`](step-progress.md) for the steps of a task still to be done.
- [`WeLineChart`](line-chart.md) for a value that changes over time.

## How it is made

`WeTimeline(…)`

- `required List<WeTimelineEntry> entries`: What happens, from the top.

## Its pieces

`WeTimelineEntry(…)`

- `required Widget title`: What happens.
- `Widget? time`: When.
- `Widget? details`: More about it.
- `WeTimelineStatus status = WeTimelineStatus.done`: How far it has come.
- `Widget? mark`: A mark of its own in place of `status`'s, such as a `WeTaskMark`: the line makes room for it.
- `String? semanticStatus`: How far it has come, in words for a screen reader; null: what goes on, is still to come or went wrong is said in the app's language, and `mark` speaks for itself; empty: nothing.

Used with it: [`WeButton`](button.md), [`WeCard`](card.md).

## Track a parcel

Read the packing event, then record delivery. A second dated entry appears. Reset the example to return to the first event.

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
          WeCard(
            child: WeTimeline(
              entries: [
                const WeTimelineEntry(
                  title: Text('Packed'),
                  time: Text('10 am'),
                ),
                if (delivered)
                  const WeTimelineEntry(
                    title: Text('Delivered'),
                    time: Text('2 pm'),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          WeButton(
            onPressed: () => setState(() => delivered = !delivered),
            child: Text(delivered ? 'Reset' : 'Record delivery'),
          ),
        ],
      ),
    ),
  );
}
```

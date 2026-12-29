# Linear progress: `MinimalLinearProgressIndicator`

Linear progress shows how far a task has come, as a bar that fills.

**Use it** when it is known how much is left, such as four files to upload.

**Use instead:**

- [`MinimalCircularProgressIndicator`](circular-progress.md) for a wait of unknown length.
- [`MinimalStepProgress`](step-progress.md) for steps people take themselves.
- [`MinimalMeter`](meter.md) for an amount that isn’t a task.

## How it is made

`MinimalLinearProgressIndicator(…)`

- `double? value`: Completed files divided by the total.
- `required String semanticLabel`: Names the task the bar measures.
- `MinimalTone tone = MinimalTone.primary`: The fill's colour: the accent for a quantity in flight, success for a goal met, warn or danger for a quota running out.
- `double? height`: Its track’s height.

## Its pieces

`MinimalTone`: `neutral`, `primary`, `success`, `warning`, `destructive`

Used with it: [`MinimalButton`](button.md).

## Track four uploads

One of four files has finished. Complete another file to advance the indicator by a quarter. Start over after the fourth.

```dart
import 'package:minimal_ui/minimal_ui.dart';

class TrackUploads extends StatefulWidget {
  const TrackUploads({super.key});
  @override
  State<TrackUploads> createState() => _TrackUploadsState();
}

class _TrackUploadsState extends State<TrackUploads> {
  int completed = 1;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 320),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        MinimalLinearProgressIndicator(
          value: completed / 4,
          semanticLabel: 'Uploading files',
        ),
        const SizedBox(height: 12),
        Text('Uploaded $completed of 4 files'),
        const SizedBox(height: 12),
        MinimalButton(
          child: Text(completed == 4 ? 'Start over' : 'Complete next file'),
          onPressed: () =>
              setState(() => completed = completed == 4 ? 1 : completed + 1),
        ),
      ],
    ),
  );
}
```

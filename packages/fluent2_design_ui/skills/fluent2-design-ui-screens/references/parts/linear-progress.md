# Linear progress: `Fluent2ProgressBar`

Linear progress shows how far a task has come, as a bar that fills.

**Use it** when it is known how much is left, such as four files to upload.

**Use instead:**

- [`Fluent2Spinner`](circular-progress.md) for a wait of unknown length.
- [`Fluent2StepProgress`](step-progress.md) for steps people take themselves.
- [`Fluent2Spinner`](meter.md) for an amount that isn’t a task.

## How it is made

`Fluent2ProgressBar(…)`

- `double? value`: Completed files divided by the total.
- `double max = 1`: The value that fills the bar.
- `Fluent2ProgressThickness thickness = Fluent2ProgressThickness.medium`: Sets the track thickness.
- `Fluent2ProgressShape shape = Fluent2ProgressShape.rounded`: Fluent's `shape`: rounded or square ends.
- `Fluent2ProgressColor color = Fluent2ProgressColor.brand`: Fluent's `color`: the fill's colour.
- `Widget? label`: The field's label over the bar.
- `Widget? hint`: The field's hint under the bar.
- `String? semanticLabel`: Names the task the bar measures.

## Its pieces

`Fluent2ProgressColor`: `brand`, `success`, `warning`, `error`

`Fluent2ProgressShape`: `rounded`, `square`

`Fluent2ProgressThickness`: `medium`, `large`

Used with it: [`Fluent2Button`](button.md).

## Track four uploads

One of four files has finished. Complete another file to advance the indicator by a quarter. Start over after the fourth.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
        Fluent2ProgressBar(
          value: completed / 4,
          semanticLabel: 'Uploading files',
        ),
        const SizedBox(height: 12),
        Text('Uploaded $completed of 4 files'),
        const SizedBox(height: 12),
        Fluent2Button(
          onPressed: () =>
              setState(() => completed = completed == 4 ? 1 : completed + 1),
          child: Text(completed == 4 ? 'Start over' : 'Complete next file'),
        ),
      ],
    ),
  );
}
```

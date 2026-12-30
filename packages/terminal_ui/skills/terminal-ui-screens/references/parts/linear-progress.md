# Linear progress: `TermProgressBar`

Linear progress shows how far a task has come, as a bar that fills.

**Use it** when it is known how much is left, such as four files to upload.

**Use instead:**

- [`TermSpinner`](circular-progress.md) for a wait of unknown length.
- [`TermSteps`](step-progress.md) for steps people take themselves.
- [`TermMeter`](meter.md) for an amount that isn’t a task.

## How it is made

`TermProgressBar(…)`

- `required double? value`: Completed files divided by the total.
- `int cols = 20`: Width of the progress track in character cells.
- `bool showPercent = true`: Prints the completed percentage beside the track.
- `Color? color`: The colour of the bar; null takes the accent colour.
- `String? semanticLabel`: Names the task the bar measures.

Used with it: [`TermButton`](button.md).

## Track four uploads

One of four files has finished. Complete another file to advance the indicator by a quarter. Start over after the fourth.

```dart
import 'package:terminal_ui/terminal_ui.dart';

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
        SizedBox(
          width: double.infinity,
          child: TermProgressBar(
            value: completed / 4,
            semanticLabel: 'Uploading files',
          ),
        ),
        const SizedBox(height: 12),
        Text('Uploaded $completed of 4 files'),
        const SizedBox(height: 12),
        TermButton(
          label: Text(completed == 4 ? 'Start over' : 'Complete next file'),
          onPressed: () =>
              setState(() => completed = completed == 4 ? 1 : completed + 1),
        ),
      ],
    ),
  );
}
```

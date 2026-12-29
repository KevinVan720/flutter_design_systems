# Linear progress: `ExpressiveLinearProgressIndicator`

Linear progress shows how far a task has come, as a bar that fills.

**Use it** when it is known how much is left, such as four files to upload.

**Use instead:**

- [`ExpressiveCircularProgressIndicator`](circular-progress.md) for a wait of unknown length.
- [`ExpressiveStepProgress`](step-progress.md) for steps people take themselves.
- [`ExpressiveMeter`](meter.md) for an amount that isn’t a task.

## How it is made

`ExpressiveLinearProgressIndicator(…)`

- `double? value`: Completed files divided by the total.
- `bool wavy = false`: Draws the expressive waveform.
- `bool expand = false`: Whether the indicator fills the width available instead of its 240dp.
- `Color? color`: The active indicator's colour (`ExpressiveProgressIndicatorTokens.activeIndicatorColor`).
- `Color? trackColor`: The track's colour (`ExpressiveProgressIndicatorTokens.trackColor`).
- `String? semanticLabel`: Names the task the bar measures.

Used with it: [`ExpressiveFilledButton`](button.md).

## Track four uploads

One of four files has finished. Complete another file to advance the indicator by a quarter. Start over after the fourth.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
        ExpressiveLinearProgressIndicator(
          value: completed / 4,
          semanticLabel: 'Uploading files',
        ),
        const SizedBox(height: 12),
        Text('Uploaded $completed of 4 files'),
        const SizedBox(height: 12),
        ExpressiveFilledButton(
          child: Text(completed == 4 ? 'Start over' : 'Complete next file'),
          onPressed: () =>
              setState(() => completed = completed == 4 ? 1 : completed + 1),
        ),
      ],
    ),
  );
}
```

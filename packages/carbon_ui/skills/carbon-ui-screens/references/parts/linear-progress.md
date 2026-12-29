# Linear progress: `CarbonProgressBar`

Linear progress shows how far a task has come, as a bar that fills.

**Use it** when it is known how much is left, such as four files to upload.

**Use instead:**

- [`CarbonSpinner`](circular-progress.md) for a wait of unknown length.
- [`CarbonStepProgress`](step-progress.md) for steps people take themselves.
- [`CarbonMeter`](meter.md) for an amount that isn’t a task.

## How it is made

`CarbonProgressBar(…)`

- `required double value`: How far, 0 to 1.
- `String? label`: Carbon's `label`, over the track.
- `String? helperText`: Carbon's `helperText`, under it.
- `bool small = false`: Carbon's `small` size: a 4-high track.
- `String? semanticLabel`: What it measures, for a screen reader; null: `label`.
- `Color? color`: The fill's colour; the style's `RawStyle.foregroundColor`, else `interactive`, when null.

Used with it: [`CarbonButton`](button.md).

## Track four uploads

One of four files has finished. Complete another file to advance the indicator by a quarter. Start over after the fourth.

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
          child: CarbonProgressBar(
            value: completed / 4,
            semanticLabel: 'Uploading files',
          ),
        ),
        const SizedBox(height: 12),
        Text('Uploaded $completed of 4 files'),
        const SizedBox(height: 12),
        CarbonButton(
          onPressed: () =>
              setState(() => completed = completed == 4 ? 1 : completed + 1),
          child: Text(completed == 4 ? 'Start over' : 'Complete next file'),
        ),
      ],
    ),
  );
}
```

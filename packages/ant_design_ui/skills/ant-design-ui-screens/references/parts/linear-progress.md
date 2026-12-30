# Linear progress: `AntProgress`

Linear progress shows how far a task has come, as a bar that fills.

**Use it** when it is known how much is left, such as four files to upload.

**Use instead:**

- [`AntSpin`](circular-progress.md) for a wait of unknown length.
- [`AntSteps`](step-progress.md) for steps people take themselves.
- [`AntMeter`](meter.md) for an amount that isn’t a task.

## How it is made

`AntProgress(…)`

- `required double? value`: How far it has come, 0 to 1; null when nobody knows.
- `double? success`: The share of the whole that is done for good, 0 to 1: green, from the start.
- `AntProgressStatus? status`: How it stands; `AntProgressStatus.success` once it is full when null.
- `bool? showInfo`: Whether the share stands beside it, or in it; on a computer when null.
- `AntSize size = AntSize.middle`: How large it is.
- `double? thickness`: How thick the line is; by its size when null.
- `int? steps`: How many pieces a bar is cut in.
- `String? semanticLabel`: What a screen reader calls it; the localized "Loading" when null.
- `Widget? info`: What is shown instead of the percentage.

`AntProgress.circle(…)`: A ring with `value`, from 0 to 1. Also takes `double? dimension`. Without `steps`.

`AntProgress.dashboard(…)`: A ring that is open at the bottom, with `value` from 0 to 1. Also takes `double? dimension`. Without `steps`.

## Its pieces

`AntProgressStatus`: `normal`, `active`, `success`, `exception`

`AntSize`: `small`, `middle`, `large`

Used with it: [`AntButton`](icon-button.md).

## Track four uploads

One of four files has finished. Complete another file to advance the indicator by a quarter. Start over after the fourth.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
          child: AntProgress(
            value: completed / 4,
            semanticLabel: 'Uploading files',
          ),
        ),
        const SizedBox(height: 12),
        Text('Uploaded $completed of 4 files'),
        const SizedBox(height: 12),
        AntButton(
          onPressed: () =>
              setState(() => completed = completed == 4 ? 1 : completed + 1),
          child: Text(completed == 4 ? 'Start over' : 'Complete next file'),
        ),
      ],
    ),
  );
}
```

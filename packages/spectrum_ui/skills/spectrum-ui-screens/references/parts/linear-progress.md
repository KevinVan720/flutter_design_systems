# Linear progress: `SpectrumProgressBar`

Linear progress shows how far a task has come, as a bar that fills.

**Use it** when it is known how much is left, such as four files to upload.

**Use instead:**

- [`SpectrumProgressCircle`](circular-progress.md) for a wait of unknown length.
- [`SpectrumStepProgress`](step-progress.md) for steps people take themselves.
- [`SpectrumMeter`](meter.md) for an amount that isn’t a task.

## How it is made

`SpectrumProgressBar(…)`

- `required double? value`: How much is done, from 0 to 1. Null shows that work goes on when the amount is unknown.
- `String? labelText`: The label.
- `String? valueText`: How much is done as a text beside the label, such as "3 of 8"; a percentage when null.
- `SpectrumSize size = SpectrumSize.m`: How thick the bar and how large the text is.
- `SpectrumStaticColor? staticColor`: White or black, for one on a picture or a coloured background.
- `String? semanticLabel`: What is in progress, for a screen reader.

## Its pieces

`SpectrumSize`: `xs`, `s`, `m`, `l`, `xl`

`SpectrumStaticColor`: `white`, `black`

Used with it: [`SpectrumButton`](button.md).

## Track four uploads

One of four files has finished. Complete another file to advance the indicator by a quarter. Start over after the fourth.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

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
          child: SpectrumProgressBar(
            value: completed / 4,
            semanticLabel: 'Uploading files',
          ),
        ),
        const SizedBox(height: 12),
        Text('Uploaded $completed of 4 files'),
        const SizedBox(height: 12),
        SpectrumButton(
          onPressed: () =>
              setState(() => completed = completed == 4 ? 1 : completed + 1),
          child: Text(completed == 4 ? 'Start over' : 'Complete next file'),
        ),
      ],
    ),
  );
}
```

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
- `String? labelText`: The label above it.
- `String? valueText`: How far it has come in words, over its end; the share in percent when null and there is a `labelText`.
- `SpectrumSize size = SpectrumSize.m`: How thick it is, 4 to 10, and how large its words are.
- `SpectrumStaticColor? staticColor`: Its colour on a picture or a coloured ground.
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

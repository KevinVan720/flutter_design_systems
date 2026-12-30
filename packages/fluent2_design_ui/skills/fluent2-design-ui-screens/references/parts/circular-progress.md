# Circular progress: `Fluent2Spinner`

Circular progress shows in a small space that a task is running.

**Use it** for a wait of unknown length, beside the thing that is busy.

**Use instead:**

- [`Fluent2ProgressBar`](linear-progress.md) when it is known how much is left.
- [`Fluent2Skeleton`](skeleton.md) for a whole part of the page that is loading.
- [`Fluent2Gauge`](gauge.md) for a reading that isn’t a task.

## How it is made

`Fluent2Spinner(…)`

- `Fluent2SpinnerSize size = Fluent2SpinnerSize.medium`: Sets the spinner size.
- `Widget? label`: Names the operation while it is running.
- `bool below = true`: Places the label beside or below the spinner.
- `bool inverted = false`: Whether it is on the brand colour, which makes it light.
- `double? value`: Sets determinate progress when a fraction is known.

## Its pieces

`Fluent2SpinnerSize`: `extraTiny`, `tiny`, `extraSmall`, `small`, `medium`, `large`, `extraLarge`, `huge`

Used with it: [`Fluent2Button`](button.md).

## Sync a folder

Start the folder sync. The example keeps it running until you choose Finish sync, so you can inspect the spinner at either text size.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class SyncFolder extends StatefulWidget {
  const SyncFolder({super.key});
  @override
  State<SyncFolder> createState() => _SyncFolderState();
}

class _SyncFolderState extends State<SyncFolder> {
  bool running = false;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 12,
    children: [
      if (running) const Fluent2Spinner(label: Text('Syncing folder')),
      if (!running) const Text('Folder ready'),
      Fluent2Button(
        onPressed: () => setState(() => running = !running),
        child: Text(running ? 'Finish sync' : 'Start sync'),
      ),
    ],
  );
}
```

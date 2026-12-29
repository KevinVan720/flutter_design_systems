# Circular progress: `ExpressiveCircularProgressIndicator`

Circular progress shows in a small space that a task is running.

**Use it** for a wait of unknown length, beside the thing that is busy.

**Use instead:**

- [`ExpressiveLinearProgressIndicator`](linear-progress.md) when it is known how much is left.
- [`ExpressiveSkeleton`](skeleton.md) for a whole part of the page that is loading.
- [`ExpressiveGauge`](gauge.md) for a reading that isn’t a task.

## How it is made

`ExpressiveCircularProgressIndicator(…)`

- `double? value`: Sets determinate progress when a fraction is known.
- `bool wavy = false`: Selects a wavy animated track.
- `Color? color`: Overrides the spinner's colour.
- `Color? trackColor`: The track's colour; a flat indeterminate indicator has none unless given one (`circularIndeterminateTrackColor` is transparent).
- `String? semanticLabel`: Names the operation while it is running.

Used with it: [`ExpressiveFilledButton`](button.md).

## Sync a folder

Start the folder sync. The example keeps it running until you choose Finish sync, so you can inspect the spinner at either text size.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
      if (running)
        const ExpressiveCircularProgressIndicator(
          semanticLabel: 'Syncing folder',
        ),
      Text(running ? 'Syncing folder' : 'Folder ready'),
      ExpressiveFilledButton(
        child: Text(running ? 'Finish sync' : 'Start sync'),
        onPressed: () => setState(() => running = !running),
      ),
    ],
  );
}
```

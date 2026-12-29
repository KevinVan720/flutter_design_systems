# Circular progress: `MinimalCircularProgressIndicator`

Circular progress shows in a small space that a task is running.

**Use it** for a wait of unknown length, beside the thing that is busy.

**Use instead:**

- [`MinimalLinearProgressIndicator`](linear-progress.md) when it is known how much is left.
- [`MinimalSkeleton`](skeleton.md) for a whole part of the page that is loading.
- [`MinimalGauge`](gauge.md) for a reading that isn’t a task.

## How it is made

`MinimalCircularProgressIndicator(…)`

- `double? value`: Sets determinate progress when a fraction is known.
- `String? semanticLabel`: Names the operation while it is running.
- `double? size`: Sets the spinner size.
- `double strokeWidth = 2`: Sets the ring’s stroke width.
- `MinimalTone tone = MinimalTone.primary`: Its colour: one of the tones.

## Its pieces

`MinimalTone`: `neutral`, `primary`, `success`, `warning`, `destructive`

Used with it: [`MinimalButton`](button.md).

## Sync a folder

Start the folder sync. The example keeps it running until you choose Finish sync, so you can inspect the spinner at either text size.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
        const MinimalCircularProgressIndicator(semanticLabel: 'Syncing folder'),
      Text(running ? 'Syncing folder' : 'Folder ready'),
      MinimalButton(
        child: Text(running ? 'Finish sync' : 'Start sync'),
        onPressed: () => setState(() => running = !running),
      ),
    ],
  );
}
```

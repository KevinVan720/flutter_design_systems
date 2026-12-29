# Circular progress: `BrutalSpinner`

Circular progress shows in a small space that a task is running.

**Use it** for a wait of unknown length, beside the thing that is busy.

**Use instead:**

- [`BrutalProgressBar`](linear-progress.md) when it is known how much is left.
- [`BrutalSkeleton`](skeleton.md) for a whole part of the page that is loading.
- [`BrutalGauge`](gauge.md) for a reading that isn’t a task.

## How it is made

`BrutalSpinner(…)`

- `double size = 24`: Sets the spinner size.
- `Color? color`: Overrides the spinner's colour.
- `String? semanticLabel`: Names the operation while it is running.

Used with it: [`BrutalButton`](button.md).

## Sync a folder

Start the folder sync. The example keeps it running until you choose Finish sync, so you can inspect the spinner at either text size.

```dart
import 'package:brutal_ui/brutal_ui.dart';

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
      if (running) const BrutalSpinner(semanticLabel: 'Syncing folder'),
      Text(running ? 'Syncing folder' : 'Folder ready'),
      BrutalButton(
        child: Text(running ? 'Finish sync' : 'Start sync'),
        onPressed: () => setState(() => running = !running),
      ),
    ],
  );
}
```

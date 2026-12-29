# Circular progress: `RetroDesktopCircularProgressIndicator`

Circular progress shows in a small space that a task is running.

**Use it** for a wait of unknown length, beside the thing that is busy.

**Use instead:**

- [`RetroDesktopLinearProgressIndicator`](linear-progress.md) when it is known how much is left.
- [`RetroDesktopSkeleton`](skeleton.md) for a whole part of the page that is loading.
- [`RetroDesktopGauge`](gauge.md) for a reading that isn’t a task.

## How it is made

`RetroDesktopCircularProgressIndicator(…)`

- `double? value`: Sets determinate progress when a fraction is known.
- `String? semanticLabel`: Names the operation while it is running.
- `double size = 32`: Sets the spinner size.

Used with it: [`RetroDesktopButton`](button.md), [`RetroDesktopSurface`](page.md).

## Sync a folder

Start the folder sync. The example keeps it running until you choose Finish sync, so you can inspect the spinner at either text size.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class SyncFolder extends StatefulWidget {
  const SyncFolder({super.key});
  @override
  State<SyncFolder> createState() => _SyncFolderState();
}

class _SyncFolderState extends State<SyncFolder> {
  bool running = false;

  @override
  Widget build(BuildContext context) => RetroDesktopSurface(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 12,
      children: [
        if (running)
          const RetroDesktopCircularProgressIndicator(
            semanticLabel: 'Syncing folder',
          ),
        Text(running ? 'Syncing folder' : 'Folder ready'),
        RetroDesktopButton(
          Text(running ? 'Finish sync' : 'Start sync'),
          onPressed: () => setState(() => running = !running),
        ),
      ],
    ),
  );
}
```

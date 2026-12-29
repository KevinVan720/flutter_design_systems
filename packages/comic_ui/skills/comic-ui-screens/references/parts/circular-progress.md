# Circular progress: `ComicCircularProgressIndicator`

Circular progress shows in a small space that a task is running.

**Use it** for a wait of unknown length, beside the thing that is busy.

**Use instead:**

- [`ComicLinearProgressIndicator`](linear-progress.md) when it is known how much is left.
- [`ComicSkeleton`](skeleton.md) for a whole part of the page that is loading.
- [`ComicGauge`](gauge.md) for a reading that isn’t a task.

## How it is made

`ComicCircularProgressIndicator(…)`

- `double? value`: Sets determinate progress when a fraction is known.
- `double size = 32`: Sets the spinner size.
- `String? semanticLabel`: Names the operation while it is running.
- `Color? color`: Overrides the spinner's colour.

Used with it: [`ComicButton`](button.md).

## Sync a folder

Start the folder sync. The example keeps it running until you choose Finish sync, so you can inspect the spinner at either text size.

```dart
import 'package:comic_ui/comic_ui.dart';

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
        const ComicCircularProgressIndicator(semanticLabel: 'Syncing folder'),
      Text(running ? 'Syncing folder' : 'Folder ready'),
      ComicButton(
        child: Text(running ? 'Finish sync' : 'Start sync'),
        onPressed: () => setState(() => running = !running),
      ),
    ],
  );
}
```

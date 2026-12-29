# Circular progress: `BacklitSpinner`

Circular progress shows in a small space that a task is running.

**Use it** for a wait of unknown length, beside the thing that is busy.

**Use instead:**

- [`BacklitProgressBar`](linear-progress.md) when it is known how much is left.
- [`BacklitSkeleton`](skeleton.md) for a whole part of the page that is loading.
- [`BacklitGauge`](gauge.md) for a reading that isn’t a task.

## How it is made

`BacklitSpinner(…)`

- `double size = 20`: The ring's diameter.
- `String? semanticLabel`: What is under way, for a screen reader.

Used with it: [`BacklitButton`](button.md).

## Sync a folder

Start the folder sync. The example keeps it running until you choose Finish sync, so you can inspect the spinner at either text size.

```dart
import 'package:backlit_ui/backlit_ui.dart';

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
      if (running) const BacklitSpinner(semanticLabel: 'Syncing folder'),
      Text(running ? 'Syncing folder' : 'Folder ready'),
      BacklitButton(
        onPressed: () => setState(() => running = !running),
        child: Text(running ? 'Finish sync' : 'Start sync'),
      ),
    ],
  );
}
```

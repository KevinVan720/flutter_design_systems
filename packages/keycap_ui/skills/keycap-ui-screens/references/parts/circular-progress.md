# Circular progress: `KeycapSpinner`

Circular progress shows in a small space that a task is running.

**Use it** for a wait of unknown length, beside the thing that is busy.

**Use instead:**

- [`KeycapProgressBar`](linear-progress.md) when it is known how much is left.
- [`KeycapSkeleton`](skeleton.md) for a whole part of the page that is loading.
- [`KeycapGauge`](gauge.md) for a reading that isn’t a task.

## How it is made

`KeycapSpinner(…)`

- `double size = 20`: Its diameter.
- `double? value`: How far a job has gone, 0 to 1, drawn as the arc's length; null while unknown (it turns).
- `String? semanticLabel`: What a screen reader hears.
- `Color? color`: The arc's colour; the accent when null.

Used with it: [`KeycapButton`](button.md).

## Sync a folder

Start the folder sync. The example keeps it running until you choose Finish sync, so you can inspect the spinner at either text size.

```dart
import 'package:keycap_ui/keycap_ui.dart';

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
      if (running) const KeycapSpinner(semanticLabel: 'Syncing folder'),
      Text(running ? 'Syncing folder' : 'Folder ready'),
      KeycapButton(
        onPressed: () => setState(() => running = !running),
        child: Text(running ? 'Finish sync' : 'Start sync'),
      ),
    ],
  );
}
```

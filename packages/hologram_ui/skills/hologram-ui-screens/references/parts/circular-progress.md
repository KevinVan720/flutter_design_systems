# Circular progress: `HologramSpinner`

Circular progress shows in a small space that a task is running.

**Use it** for a wait of unknown length, beside the thing that is busy.

**Use instead:**

- [`HologramProgress`](linear-progress.md) when it is known how much is left.
- [`HologramSkeleton`](skeleton.md) for a whole part of the page that is loading.
- [`HologramGauge`](gauge.md) for a reading that isn’t a task.

## How it is made

`HologramSpinner(…)`

- `double? value`: The amount done, 0 to 1; null while it is not known.
- `double? size`: Its size; 20, grown with the text, when null.
- `HologramTone? tone`: A status its light speaks in.
- `String? semanticLabel`: What a screen reader calls it.

## Its pieces

`HologramTone`: `info`, `success`, `warning`, `danger`

Used with it: [`HologramButton`](button.md).

## Sync a folder

Start the folder sync. The example keeps it running until you choose Finish sync, so you can inspect the spinner at either text size.

```dart
import 'package:hologram_ui/hologram_ui.dart';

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
      if (running) const HologramSpinner(semanticLabel: 'Syncing folder'),
      Text(running ? 'Syncing folder' : 'Folder ready'),
      HologramButton(
        onPressed: () => setState(() => running = !running),
        child: Text(running ? 'Finish sync' : 'Start sync'),
      ),
    ],
  );
}
```

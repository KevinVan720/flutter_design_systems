# Circular progress: `CarbonSpinner`

Circular progress shows in a small space that a task is running.

**Use it** for a wait of unknown length, beside the thing that is busy.

**Use instead:**

- [`CarbonProgressBar`](linear-progress.md) when it is known how much is left.
- [`CarbonSkeleton`](skeleton.md) for a whole part of the page that is loading.
- [`CarbonGauge`](gauge.md) for a reading that isn’t a task.

## How it is made

`CarbonSpinner(…)`

- `double? value`: The share done, 0 to 1; null while it is not known.
- `double? size`: Its side; null: the style's size, else 28.
- `Color? color`: Its colour; null: `RawStyle.foregroundColor`, else the theme's accent.
- `String? semanticLabel`: What a screen reader hears; null: the app's "Loading".

Used with it: [`CarbonButton`](button.md).

## Sync a folder

Start the folder sync. The example keeps it running until you choose Finish sync, so you can inspect the spinner at either text size.

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
      if (running) const CarbonSpinner(semanticLabel: 'Syncing folder'),
      Text(running ? 'Syncing folder' : 'Folder ready'),
      CarbonButton(
        onPressed: () => setState(() => running = !running),
        child: Text(running ? 'Finish sync' : 'Start sync'),
      ),
    ],
  );
}
```

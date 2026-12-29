# Skeleton: `AuroraSkeleton`

A skeleton shows the shape of content that is still loading.

**Use it** for a page or a list that takes longer than a moment.

**Use instead:**

- [`AuroraSpinner`](circular-progress.md) for a task people started.
- [`AuroraStatusView`](empty-state.md) when there is nothing to load yet.
- [`AuroraStatusView`](status-view.md) when loading failed.

## How it is made

`AuroraSkeleton(…)`

- `double? width`: The width of the bar. Null fills the row.
- `double height = 96`: The height of the bar. `AuroraSkeleton.circle` makes a round one.
- `String? semanticLabel`: What is loading, for a screen reader.

`AuroraSkeleton.text(…)`: The place of a line of words, as high as they are at the reader's text size. Without `height`.

`AuroraSkeleton.circle(…)`: The place of an avatar or a round button. Also takes `double size = 36`. Without `width`, `height`.

Used with it: [`AuroraButton`](button.md).

## Load file details

Read the loading state, then choose Show details. The placeholder gives way to a file name and its owner. Choose Reload to try again.

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

class LoadFileDetails extends StatefulWidget {
  const LoadFileDetails({super.key});
  @override
  State<LoadFileDetails> createState() => _LoadFileDetailsState();
}

class _LoadFileDetailsState extends State<LoadFileDetails> {
  bool loading = true;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 280),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 10,
      children: [
        if (loading) ...[
          const Text('Loading file details'),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              AuroraSkeleton(width: 176, height: 14),
              AuroraSkeleton(width: 120, height: 12),
            ],
          ),
        ] else ...[
          const Text('Planning notes'),
          const Text('Owner: Mara Chen'),
        ],
        AuroraButton(
          onPressed: () => setState(() => loading = !loading),
          child: Text(loading ? 'Show details' : 'Reload'),
        ),
      ],
    ),
  );
}
```

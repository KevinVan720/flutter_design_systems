# Skeleton: `HologramSkeleton`

A skeleton shows the shape of content that is still loading.

**Use it** for a page or a list that takes longer than a moment.

**Use instead:**

- [`HologramSpinner`](circular-progress.md) for a task people started.
- [`HologramStatusView`](empty-state.md) when there is nothing to load yet.
- [`HologramStatusView`](status-view.md) when loading failed.

## How it is made

`HologramSkeleton(…)`

- `double? width`: Its width; null fills the room.
- `double? height = 16`: Its height; null for a line of body text.
- `double? radius`: Its corners' radius; the theme's control radius when null.
- `String? semanticLabel`: What a screen reader says for it; null says nothing.

`HologramSkeleton.text(…)`: A line of text's stand-in: as tall as a line of body text's capitals. Without `height`, `radius`.

`HologramSkeleton.circle(…)`: A disc `size` across (an avatar's stand-in). Also takes `double size = 40`. Without `width`, `height`, `radius`.

Used with it: [`HologramButton`](button.md).

## Load file details

Read the loading state, then choose Show details. The placeholder gives way to a file name and its owner. Choose Reload to try again.

```dart
import 'package:hologram_ui/hologram_ui.dart';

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
              HologramSkeleton(width: 176, height: 16),
              HologramSkeleton(width: 120, height: 12),
            ],
          ),
        ] else ...[
          const Text('Planning notes'),
          const Text('Owner: Mara Chen'),
        ],
        HologramButton(
          onPressed: () => setState(() => loading = !loading),
          child: Text(loading ? 'Show details' : 'Reload'),
        ),
      ],
    ),
  );
}
```

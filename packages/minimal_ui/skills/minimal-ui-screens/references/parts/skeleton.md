# Skeleton: `MinimalSkeleton`

A skeleton shows the shape of content that is still loading.

**Use it** for a page or a list that takes longer than a moment.

**Use instead:**

- [`MinimalCircularProgressIndicator`](circular-progress.md) for a task people started.
- [`MinimalEmptyState`](empty-state.md) when there is nothing to load yet.
- [`MinimalStatusView`](status-view.md) when loading failed.

## How it is made

`MinimalSkeleton(…)`

- `double? width`: Null fills the width it is given (160 in a `Row`, which gives none).
- `double? height`: Its height; null takes the style's, else 12.
- `OutlinedBorder? shape`: The block's outline; null takes `shapes.mark`.

`MinimalSkeleton.text(…)`: `lines` lines of text, a body's line apart, the last at 60%. Also takes `int lines = 3`. Without `width`, `height`, `shape`.

`MinimalSkeleton.circle(…)`: A circle `size` across: an avatar loading. Also takes `double size = 32`. Without `width`, `height`, `shape`.

Used with it: [`MinimalButton`](button.md).

## Load file details

Read the loading state, then choose Show details. The placeholder gives way to a file name and its owner. Choose Reload to try again.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
          const MinimalSkeleton.text(lines: 2),
        ] else ...[
          const Text('Planning notes'),
          const Text('Owner: Mara Chen'),
        ],
        MinimalButton(
          child: Text(loading ? 'Show details' : 'Reload'),
          onPressed: () => setState(() => loading = !loading),
        ),
      ],
    ),
  );
}
```

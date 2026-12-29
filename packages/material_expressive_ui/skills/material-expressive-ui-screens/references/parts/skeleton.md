# Skeleton: `ExpressiveSkeleton`

A skeleton shows the shape of content that is still loading.

**Use it** for a page or a list that takes longer than a moment.

**Use instead:**

- [`ExpressiveCircularProgressIndicator`](circular-progress.md) for a task people started.
- [`ExpressiveEmptyState`](empty-state.md) when there is nothing to load yet.
- [`ExpressiveStatusView`](status-view.md) when loading failed.

## How it is made

`ExpressiveSkeleton(…)`

- `double? width`: The skeleton's width; null fills the width it is given (160 in a `Row`, which gives none).
- `required double? height`: The skeleton's height.
- `ExpressiveCorner corner = ExpressiveCorner.large`: The block's corner step.

`ExpressiveSkeleton.circle(…)`: A circle `size` across. Also takes `required double size`. Without `width`, `height`, `corner`.

`ExpressiveSkeleton.text(…)`: `lines` lines of text in `textStyle` (body medium), the last one short. Also takes `int lines = 3`, `TextStyle? textStyle`. Without `width`, `height`, `corner`.

## Its pieces

`ExpressiveCorner`: `none`, `extraSmall`, `small`, `medium`, `large`, `largeIncreased`, `extraLarge`, `extraLargeIncreased`, `extraExtraLarge`, `full`

Used with it: [`ExpressiveFilledButton`](button.md).

## Load file details

Read the loading state, then choose Show details. The placeholder gives way to a file name and its owner. Choose Reload to try again.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
          const ExpressiveSkeleton.text(lines: 2),
        ] else ...[
          const Text('Planning notes'),
          const Text('Owner: Mara Chen'),
        ],
        ExpressiveFilledButton(
          child: Text(loading ? 'Show details' : 'Reload'),
          onPressed: () => setState(() => loading = !loading),
        ),
      ],
    ),
  );
}
```

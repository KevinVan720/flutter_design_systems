# Skeleton: `Fluent2Skeleton`

A skeleton shows the shape of content that is still loading.

**Use it** for a page or a list that takes longer than a moment.

**Use instead:**

- [`Fluent2Spinner`](circular-progress.md) for a task people started.
- [`Fluent2EmptyState`](empty-state.md) when there is nothing to load yet.
- [`Fluent2StatusView`](status-view.md) when loading failed.

## How it is made

`Fluent2Skeleton(…)`

- `required Widget child`: Placeholder items arranged like the arriving content.
- `Fluent2SkeletonAppearance appearance = Fluent2SkeletonAppearance.opaque`: Fluent's `appearance`: opaque or translucent.
- `Fluent2SkeletonAnimation animation = Fluent2SkeletonAnimation.wave`: Selects the shimmer or pulse treatment.
- `String? semanticLabel`: Supplies a description of the loading state.

## Its pieces

`Fluent2SkeletonAnimation`: `wave`, `pulse`

`Fluent2SkeletonAppearance`: `opaque`, `translucent`

`Fluent2SkeletonItem(…)`

- `Fluent2SkeletonShape shape = Fluent2SkeletonShape.rectangle`: Fluent's `shape`: rectangle, circle or square.
- `double size = 16`: A rectangle's height, a circle's or square's side.
- `double? width`: A rectangle's width; null fills the width it is given (160 in a `Row`, which gives none).

Used with it: [`Fluent2Button`](button.md).

## Load file details

Read the loading state, then choose Show details. The placeholder gives way to a file name and its owner. Choose Reload to try again.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
          const Fluent2Skeleton(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [
                Fluent2SkeletonItem(width: 176),
                Fluent2SkeletonItem(width: 120),
              ],
            ),
          ),
        ] else ...[
          const Text('Planning notes'),
          const Text('Owner: Mara Chen'),
        ],
        Fluent2Button(
          onPressed: () => setState(() => loading = !loading),
          child: Text(loading ? 'Show details' : 'Reload'),
        ),
      ],
    ),
  );
}
```

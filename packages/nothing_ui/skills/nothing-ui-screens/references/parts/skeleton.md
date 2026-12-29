# Skeleton: `NothingSkeleton`

A skeleton shows the shape of content that is still loading.

**Use it** for a page or a list that takes longer than a moment.

**Use instead:**

- [`NothingSpinner`](circular-progress.md) for a task people started.
- [`NothingStatusView`](empty-state.md) when there is nothing to load yet.
- [`NothingStatusView`](status-view.md) when loading failed.

## How it is made

`NothingSkeleton(…)`

- `double? width`: The width of the bar. Null fills the row.
- `double height = 96`: The height of the bar. `NothingSkeleton.circle` makes a round one.
- `String? semanticLabel`: What is loading, for a screen reader.

`NothingSkeleton.text(…)`: The place of a line of words, as high as they are at the reader's text size. Without `height`.

`NothingSkeleton.circle(…)`: The place of an avatar or a round button. Also takes `double size = 36`. Without `width`, `height`.

Used with it: [`NothingButton`](button.md).

## Load file details

Read the loading state, then choose Show details. The placeholder gives way to a file name and its owner. Choose Reload to try again.

```dart
import 'package:nothing_ui/nothing_ui.dart';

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
              NothingSkeleton(width: 176, height: 14),
              NothingSkeleton(width: 120, height: 12),
            ],
          ),
        ] else ...[
          const Text('Planning notes'),
          const Text('Owner: Mara Chen'),
        ],
        NothingButton(
          onPressed: () => setState(() => loading = !loading),
          child: Text(loading ? 'Show details' : 'Reload'),
        ),
      ],
    ),
  );
}
```

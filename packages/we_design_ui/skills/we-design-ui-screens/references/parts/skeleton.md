# Skeleton: `WeSkeleton`

A skeleton shows the shape of content that is still loading.

**Use it** for a page or a list that takes longer than a moment.

**Use instead:**

- [`WeSpinner`](circular-progress.md) for a task people started.
- [`WeStatusView`](empty-state.md) when there is nothing to load yet.
- [`WeStatusView`](status-view.md) when loading failed.

## How it is made

`WeSkeleton(…)`

- `double? width`: How wide it is; null fills the room, and is 160 in a `Row`, which gives none.
- `double height = 96`: How high it is.
- `String? semanticLabel`: What a screen reader says for it; null, nothing.

`WeSkeleton.text(…)`: The place of a line of words, as high as they are at the reader's text size. Without `height`.

`WeSkeleton.avatar(…)`: The place of an avatar. Also takes `double size = 40`. Without `width`, `height`.

Used with it: [`WeButton`](button.md).

## Load file details

Read the loading state, then choose Show details. The placeholder gives way to a file name and its owner. Choose Reload to try again.

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
              WeSkeleton(width: 176, height: 14),
              WeSkeleton(width: 120, height: 12),
            ],
          ),
        ] else ...[
          const Text('Planning notes'),
          const Text('Owner: Mara Chen'),
        ],
        WeButton(
          onPressed: () => setState(() => loading = !loading),
          child: Text(loading ? 'Show details' : 'Reload'),
        ),
      ],
    ),
  );
}
```

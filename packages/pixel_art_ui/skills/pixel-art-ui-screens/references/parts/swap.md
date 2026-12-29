# Swap: `PixelSwap`

A swap changes a word, an icon or another small piece where it stands, and its width follows.

**Use it** for the answer to a press, right where it was made, such as Copy that turns into Copied. A word that never changes is plain text.

**Use instead:**

- [`showPixelToast`](toast.md) for an answer that needs more words, or an Undo.
- [`PixelCounter`](counter.md) for a number that goes up and down.
- [`PixelWorkMark`](work-mark.md) for the state of a piece of work.

## How it is made

`PixelSwap<T>(…)`

- `required T value`: What it shows now. A new value changes what stands here.
- `required RawSwapBuilder<T> builder`: Builds what a value looks like.
- `AlignmentGeometry? alignment`: Where the old and the new meet while the size changes.

Used with it: [`PixelButton`](button.md), [`PixelGrid`](drawn-in-pixels.md), [`PixelText`](drawn-in-pixels.md).

## Follow a maker

Press Follow, and press again before it has settled: the first word comes back from where it was.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

class FollowMaker extends StatefulWidget {
  const FollowMaker({super.key});
  @override
  State<FollowMaker> createState() => _FollowMakerState();
}

class _FollowMakerState extends State<FollowMaker> {
  bool following = false;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: PixelGrid.of(context).art(6),
        children: [
          const PixelText('Ada Moreau, ceramics'),
          PixelButton.primary(
            onPressed: () => setState(() => following = !following),
            child: PixelSwap(
              value: following,
              builder: (context, following) =>
                  Text(following ? 'Following' : 'Follow'),
            ),
          ),
        ],
      ),
    ),
  );
}
```

# Swap: `ExpressiveSwap`

A swap changes a word, an icon or another small piece where it stands, and its width follows.

**Use it** for the answer to a press, right where it was made, such as Copy that turns into Copied. A word that never changes is plain text.

**Use instead:**

- [`showExpressiveSnackBar`](toast.md) for an answer that needs more words, or an Undo.
- [`ExpressiveCounter`](counter.md) for a number that goes up and down.
- [`ExpressiveWorkMark`](work-mark.md) for the state of a piece of work.

## How it is made

`ExpressiveSwap<T>(…)`

- `required T value`: What it shows now. A new value changes what stands here.
- `required RawSwapBuilder<T> builder`: Builds what a value looks like.
- `AlignmentGeometry? alignment`: Where the old and the new meet while the size changes.

Used with it: [`ExpressiveFilledButton`](button.md).

## Follow a maker

Press Follow, and press again before it has settled: the first word comes back from where it was.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
        spacing: 12,
        children: [
          const Text('Ada Moreau, ceramics'),
          ExpressiveFilledButton(
            onPressed: () => setState(() => following = !following),
            child: ExpressiveSwap(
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

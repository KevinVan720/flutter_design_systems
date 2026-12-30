# Swap: `GlossSwap`

A swap changes a word, an icon or another small piece where it stands, and its width follows.

**Use it** for the answer to a press, right where it was made, such as Copy that turns into Copied. A word that never changes is plain text.

**Use instead:**

- [`showGlossToast`](toast.md) for an answer that needs more words, or an Undo.
- [`GlossCounter`](counter.md) for a number that goes up and down.
- [`GlossWorkMark`](work-mark.md) for the state of a piece of work.

## How it is made

`GlossSwap<T>(…)`

- `required T value`: What is shown; changing it plays the transition.
- `required RawSwapBuilder<T> builder`: Builds the widget for a value.
- `AlignmentGeometry? alignment`: Where both stand while the size changes; where the old one stood when null.

Used with it: [`GlossButton`](button.md).

## Follow a maker

Press Follow, and press again before it has settled: the first word comes back from where it was.

```dart
import 'package:gloss_ui/gloss_ui.dart';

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
          GlossButton.filled(
            onPressed: () => setState(() => following = !following),
            child: GlossSwap(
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

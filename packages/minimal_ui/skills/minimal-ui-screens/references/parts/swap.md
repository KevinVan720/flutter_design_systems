# Swap: `MinimalSwap`

A swap changes a word, an icon or another small piece where it stands, and its width follows.

**Use it** for the answer to a press, right where it was made, such as Copy that turns into Copied. A word that never changes is plain text.

**Use instead:**

- [`showMinimalSnackBar`](toast.md) for an answer that needs more words, or an Undo.
- [`MinimalCounter`](counter.md) for a number that goes up and down.
- [`MinimalStatusIcon`](work-mark.md) for the state of a piece of work.

## How it is made

`MinimalSwap<T>(…)`

- `required T value`: What it shows.
- `required RawSwapBuilder<T> builder`: Builds the content for a value.
- `AlignmentGeometry? alignment`: How the old and the new content line up while the size changes; null keeps the place of the old one.

Used with it: [`MinimalButton`](button.md).

## Follow a maker

Press Follow, and press again before it has settled: the first word comes back from where it was.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
          MinimalButton(
            onPressed: () => setState(() => following = !following),
            child: MinimalSwap(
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

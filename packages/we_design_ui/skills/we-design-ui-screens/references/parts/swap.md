# Swap: `WeSwap`

A swap changes a word, an icon or another small piece where it stands, and its width follows.

**Use it** for the answer to a press, right where it was made, such as Copy that turns into Copied. A word that never changes is plain text.

**Use instead:**

- [`showWeToast`](toast.md) for an answer that needs more words, or an Undo.
- [`WeCounter`](counter.md) for a number that goes up and down.
- [`WeTaskMark`](work-mark.md) for the state of a piece of work.

## How it is made

`WeSwap<T>(…)`

- `required T value`: What is shown; another value is a change.
- `required RawSwapBuilder<T> builder`: Builds the piece for a value.
- `AlignmentGeometry? alignment`: Where the pieces stand while the size moves; null: where the old one stood, in a button with room to spare as in one that hugs it.

Used with it: [`WeButton`](button.md).

## Follow a maker

Press Follow, and press again before it has settled: the first word comes back from where it was.

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
          WeButton(
            onPressed: () => setState(() => following = !following),
            child: WeSwap(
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

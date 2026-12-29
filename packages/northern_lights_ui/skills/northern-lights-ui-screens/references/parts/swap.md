# Swap: `AuroraSwap`

A swap changes a word, an icon or another small piece where it stands, and its width follows.

**Use it** for the answer to a press, right where it was made, such as Copy that turns into Copied. A word that never changes is plain text.

**Use instead:**

- [`showAuroraToast`](toast.md) for an answer that needs more words, or an Undo.
- [`AuroraCounter`](counter.md) for a number that goes up and down.
- [`AuroraWorkMark`](work-mark.md) for the state of a piece of work.

## How it is made

`AuroraSwap<T>(…)`

- `required T value`: What to show now. A new value starts the change.
- `required RawSwapBuilder<T> builder`: Builds what a value looks like.
- `AlignmentGeometry? alignment`: Where the old and the new line up while the size changes. By default the old one stays where it stands.

Used with it: [`AuroraButton`](button.md).

## Follow a maker

Press Follow, and press again before it has settled: the first word comes back from where it was.

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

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
          AuroraButton(
            onPressed: () => setState(() => following = !following),
            child: AuroraSwap(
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

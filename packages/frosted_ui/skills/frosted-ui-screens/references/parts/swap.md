# Swap: `FrostedSwap`

A swap changes a word, an icon or another small piece where it stands, and its width follows. Use it to answer an action where it was made, such as Copy that turns into Copied; use a toast when the answer needs more words or an Undo.

## How it is made

`FrostedSwap<T>(…)`

- `required T value`: What it shows now. A new value changes what stands here.
- `required RawSwapBuilder<T> builder`: Builds what a value looks like.
- `AlignmentGeometry alignment = AlignmentDirectional.centerStart`: Where the old and the new meet while the size changes.

Used with it: [`FrostedButton`](button.md).

## Follow a maker

Press Follow, and press again before it has settled: the first word comes back from where it was.

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
          FrostedButton(
            onPressed: () => setState(() => following = !following),
            child: FrostedSwap(
              value: following,
              alignment: Alignment.center,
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

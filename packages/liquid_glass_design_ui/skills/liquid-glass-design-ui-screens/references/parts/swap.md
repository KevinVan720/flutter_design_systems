# Swap: `GlassSwap`

A swap changes a word, an icon or another small piece where it stands, and its width follows.

**Use it** for the answer to a press, right where it was made, such as Copy that turns into Copied. A word that never changes is plain text.

**Use instead:**

- [`GlassToaster.show`](toast.md) for an answer that needs more words, or an Undo.
- [`GlassCounter`](counter.md) for a number that goes up and down.
- [`GlassWorkMark`](work-mark.md) for the state of a piece of work.

## How it is made

`GlassSwap<T>(…)`

- `required T value`: What it shows now. A new value changes what stands here.
- `required Widget Function(BuildContext, T) builder`: Builds what a value looks like.
- `AlignmentGeometry? alignment`: Where the old and the new meet while the size changes.

`GlassSwap<T>.symbol(…)`: Changes one icon for another.

Used with it: [`GlassButton`](icon-button.md).

## Follow a maker

Press Follow, and press again before it has settled: the first word comes back from where it was.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class FollowMaker extends StatefulWidget {
  const FollowMaker({super.key});

  @override
  State<FollowMaker> createState() => _FollowMakerState();
}

class _FollowMakerState extends State<FollowMaker> {
  bool following = false;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      const Text('Ada Moreau, ceramics'),
      const SizedBox(height: 12),
      GlassButton(
        onPressed: () => setState(() => following = !following),
        child: GlassSwap(
          value: following,
          builder: (context, following) =>
              Text(following ? 'Following' : 'Follow'),
        ),
      ),
    ],
  );
}
```

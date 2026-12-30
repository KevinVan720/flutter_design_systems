# Swap: `LedgerSwap`

A swap changes a word, an icon or another small piece where it stands, and its width follows.

**Use it** for the answer to a press, right where it was made, such as Copy that turns into Copied. A word that never changes is plain text.

**Use instead:**

- [`LedgerToast.show`](toast.md) for an answer that needs more words, or an Undo.
- [`LedgerCounter`](counter.md) for a number that goes up and down.
- [`LedgerWorkMark`](work-mark.md) for the state of a piece of work.

## How it is made

`LedgerSwap<T>(…)`

- `required T value`: What is shown; another value starts the animation.
- `required RawSwapBuilder<T> builder`: Builds the widget for a value.
- `AlignmentGeometry? alignment`: Where the widgets are while the size changes; null keeps the place of the old one.

Used with it: [`LedgerButton`](button.md).

## Follow a maker

Press Follow, and press again before it has settled: the first word comes back from where it was.

```dart
import 'package:ledger_ui/ledger_ui.dart';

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
          LedgerButton.filled(
            LedgerSwap(
              value: following,
              builder: (context, following) =>
                  Text(following ? 'Following' : 'Follow'),
            ),
            onPressed: () => setState(() => following = !following),
          ),
        ],
      ),
    ),
  );
}
```

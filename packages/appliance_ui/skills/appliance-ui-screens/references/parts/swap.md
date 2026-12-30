# Swap: `ApplianceSwap`

A swap changes a word, an icon or another small piece where it stands, and its width follows.

**Use it** for the answer to a press, right where it was made, such as Copy that turns into Copied. A word that never changes is plain text.

**Use instead:**

- [`showApplianceToast`](toast.md) for an answer that needs more words, or an Undo.
- [`ApplianceCounter`](counter.md) for a number that goes up and down.
- [`ApplianceWorkMark`](work-mark.md) for the state of a piece of work.

## How it is made

`ApplianceSwap<T>(…)`

- `required T value`: The value; another one starts the change.
- `required RawSwapBuilder<T> builder`: Builds the widget for a value.
- `AlignmentGeometry? alignment`: Where the widgets stand while the size changes; null keeps the place of the old one.

Used with it: [`ApplianceButton`](button.md).

## Follow a maker

Press Follow, and press again before it has settled: the first word comes back from where it was.

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
          ApplianceButton.filled(
            onPressed: () => setState(() => following = !following),
            child: ApplianceSwap(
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

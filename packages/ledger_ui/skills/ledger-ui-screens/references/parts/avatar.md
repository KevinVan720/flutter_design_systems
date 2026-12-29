# Avatar: `LedgerAvatar`

An avatar stands for a person, with a photo or initials.

**Use it** beside a name, or where there is no room for one.

**Use instead:**

- [`LedgerAvatarStack`](avatar-group.md) for several people.
- [`LedgerMedia`](media.md) for a picture of anything else.

## How it is made

`LedgerAvatar(…)`

- `required String initials`: One or two letters.
- `String? semanticLabel`: Supplies the accessible name for the avatar or its action.
- `VoidCallback? onTap`: Runs when the reader activates the component. Leave it unset for a read-only item.
- `FocusNode? focusNode`: Supplies a focus node owned and disposed by the caller.
- `bool autofocus = false`: Requests focus when the control first appears.
- `AlignmentDirectional tapAlignment = AlignmentDirectional.center`: Positions the avatar within its larger hit target.
- `double? maxTextScale = LedgerTag.textScale`: The most the disc and its letters grows with the reader's text: `LedgerTag.textScale` (130%) by default, null to follow the app's text all the way.

Used with it: [`LedgerButton`](button.md).

## Switch reviewers

Switch between Ana Lee and Jo Ray. Compare the initials on the avatar with the full name beneath it.

```dart
import 'package:ledger_ui/ledger_ui.dart';

class SwitchReviewer extends StatefulWidget {
  const SwitchReviewer({super.key});
  @override
  State<SwitchReviewer> createState() => _SwitchReviewerState();
}

class _SwitchReviewerState extends State<SwitchReviewer> {
  bool ana = true;
  @override
  Widget build(BuildContext context) {
    final name = ana ? 'Ana Lee' : 'Jo Ray';
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 440),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LedgerAvatar(initials: ana ? 'AL' : 'JR', semanticLabel: name),
          const SizedBox(height: 12),
          Text(name),
          const SizedBox(height: 12),
          LedgerButton(
            Text('Switch reviewer'),
            onPressed: () => setState(() => ana = !ana),
          ),
        ],
      ),
    );
  }
}
```

# Avatar: `LedgerAvatar`

An avatar stands for a person, with a photo or initials.

**Use it** beside a name, or where there is no room for one.

**Use instead:**

- [`LedgerAvatarStack`](avatar-group.md) for several people.
- [`LedgerMedia`](media.md) for a picture of anything else.

## How it is made

`LedgerAvatar(…)`

- `required String initials`: One or two letters.
- `String? semanticLabel`: The name for a screen reader; null reads the initials.
- `VoidCallback? onTap`: Called when pressed; null makes it only a picture.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `AlignmentDirectional tapAlignment = AlignmentDirectional.center`: Where the avatar is in the area that can be pressed, when that is larger.
- `double? maxTextScale = LedgerTag.textScale`: The most it grows with the device's text size, as a multiple; null has no limit.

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

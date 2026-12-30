# Followed list: `ApplianceFollowEnd`

A followed list stays at its newest row while rows come in, and lets go as soon as the reader looks elsewhere in it. A button then leads back and counts what is new.

**Use it** for rows that keep coming at the end, such as a chat or a log.

**Use instead:**

- [`ApplianceAnimatedRows`](animated-rows.md) for rows that come and go anywhere in a list.
- [`ApplianceScrollArea`](scroll-area.md) for a list that stays as it is.
- [`ApplianceRefresh`](pull-to-refresh.md) for news people ask for themselves.

## How it is made

`ApplianceFollowEnd(…)`

- `required ScrollController controller`: The controller of `child`.
- `required Widget child`: A vertical scroll view with `controller`, and its newest row last.
- `GlobalKey<State<StatefulWidget>>? keepInView`: The key of the row that must stay in view, as the last question in a chat.
- `AlignmentGeometry alignment = Alignment.bottomCenter`: Where the button stands over the list.
- `int newCount = 0`: How many rows have come since the user scrolled away, which you count with `onFollowingChanged`; 0 shows no number.
- `ValueChanged<bool>? onFollowingChanged`: Called with false when the user scrolls away from the end, and with true when the list follows it again.
- `String? semanticLabel`: The name of the button for a screen reader; null uses `RawWidgetsLocalizations.followEndLabel` in the user's language.
- `String Function(int)? newLabel`: The text on the button for a number of new rows; null uses `RawWidgetsLocalizations.newCountLabel` in the user's language.

Used with it: [`ApplianceButton`](button.md).

## Read messages as they come

Receive a message: the list moves up to show it. Scroll up and receive two more: the list stays where you read, and the button says how many are new. Press it to go back to the newest.

```dart
import 'package:appliance_ui/appliance_ui.dart';

class ReadMessages extends StatefulWidget {
  const ReadMessages({super.key});
  @override
  State<ReadMessages> createState() => _ReadMessagesState();
}

class _ReadMessagesState extends State<ReadMessages> {
  final scroll = ScrollController();
  int messages = 12, seen = 12;
  bool atEnd = true;

  @override
  void dispose() {
    scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          SizedBox(
            height: 180,
            child: ApplianceFollowEnd(
              controller: scroll,
              newCount: atEnd ? 0 : messages - seen,
              onFollowingChanged: (following) => setState(() {
                atEnd = following;
                seen = messages;
              }),
              child: ListView.builder(
                controller: scroll,
                itemCount: messages,
                itemBuilder: (context, i) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Text('Message ${i + 1}'),
                ),
              ),
            ),
          ),
          ApplianceButton.filled(
            onPressed: () => setState(() => messages++),
            child: const Text('Receive a message'),
          ),
        ],
      ),
    ),
  );
}
```

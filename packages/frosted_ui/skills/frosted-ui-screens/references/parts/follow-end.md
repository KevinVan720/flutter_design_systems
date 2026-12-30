# Followed list: `FrostedFollowEnd`

A followed list stays at its newest row while rows come in, and lets go as soon as the reader looks elsewhere in it. A button then leads back and counts what is new.

**Use it** for rows that keep coming at the end, such as a chat or a log.

**Use instead:**

- [`FrostedAnimatedRows`](animated-rows.md) for rows that come and go anywhere in a list.
- [`FrostedScrollArea`](scroll-area.md) for a list that stays as it is.
- [`FrostedRefreshIndicator`](pull-to-refresh.md) for news people ask for themselves.

## How it is made

`FrostedFollowEnd(…)`

- `required ScrollController controller`: The controller of the list.
- `required Widget child`: The list that scrolls, with its newest row last.
- `GlobalKey<State<StatefulWidget>>? keepInView`: The key of a row that stays visible, as the last question of a chat.
- `AlignmentGeometry alignment = Alignment.bottomCenter`: Where the button is over the list.
- `int newCount = 0`: How many rows came since the reader scrolled away (`onFollowingChanged`); 0 shows no number.
- `ValueChanged<bool>? onFollowingChanged`: Called when the list stops following its end, and when it follows again.
- `String? semanticLabel`: The name of the button for a screen reader; null uses `RawWidgetsLocalizations.followEndLabel`.
- `String Function(int)? newLabel`: The label of the button for a number of new rows; null uses `RawWidgetsLocalizations.newCountLabel`.

Used with it: [`FrostedButton`](button.md).

## Read messages as they come

Receive a message: the list moves up to show it. Scroll up and receive two more: the list stays where you read, and the button says how many are new. Press it to go back to the newest.

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
            child: FrostedFollowEnd(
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
          FrostedButton(
            onPressed: () => setState(() => messages++),
            child: const Text('Receive a message'),
          ),
        ],
      ),
    ),
  );
}
```

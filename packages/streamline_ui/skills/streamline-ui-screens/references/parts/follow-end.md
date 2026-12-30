# Followed list: `StreamlineFollowEnd`

A followed list stays at its newest row while rows come in, and lets go as soon as the reader looks elsewhere in it. A button then leads back and counts what is new.

**Use it** for rows that keep coming at the end, such as a chat or a log.

**Use instead:**

- [`StreamlineAnimatedRows`](animated-rows.md) for rows that come and go anywhere in a list.
- [`StreamlineScrollArea`](scroll-area.md) for a list that stays as it is.
- [`StreamlineRefreshIndicator`](pull-to-refresh.md) for news people ask for themselves.

## How it is made

`StreamlineFollowEnd(…)`

- `required ScrollController controller`: The scroll controller of `child`.
- `required Widget child`: A vertical scroll view with `controller`, its newest row last.
- `GlobalKey<State<StatefulWidget>>? keepInView`: The key of a row that mustn't scroll out at the top, as the last question in a chat.
- `AlignmentGeometry alignment = Alignment.bottomCenter`: Where the button stands over the list.
- `int newCount = 0`: The number of rows that came since the list let go of its end (`onFollowingChanged`); 0 shows no number.
- `ValueChanged<bool>? onFollowingChanged`: Called when the list lets go of its end, and when it follows it again.
- `String? semanticLabel`: The name of the button for a screen reader; null uses `RawWidgetsLocalizations.followEndLabel`, in the user's language.
- `String Function(int)? newLabel`: The label of the button for a number of new rows; null uses `RawWidgetsLocalizations.newCountLabel`, in the user's language.

Used with it: [`StreamlineButton`](button.md).

## Read messages as they come

Receive a message: the list moves up to show it. Scroll up and receive two more: the list stays where you read, and the button says how many are new. Press it to go back to the newest.

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
            child: StreamlineFollowEnd(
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
          StreamlineButton.primary(
            onPressed: () => setState(() => messages++),
            child: const Text('Receive a message'),
          ),
        ],
      ),
    ),
  );
}
```

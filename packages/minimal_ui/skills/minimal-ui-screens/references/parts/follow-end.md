# Followed list: `MinimalFollowEnd`

A followed list stays at its newest row while rows come in, and lets go as soon as the reader looks elsewhere in it. A button then leads back and counts what is new.

**Use it** for rows that keep coming at the end, such as a chat or a log.

**Use instead:**

- [`MinimalAnimatedRows`](animated-rows.md) for rows that come and go anywhere in a list.
- [`MinimalScrollArea`](scroll-area.md) for a list that stays as it is.
- [`MinimalRefreshIndicator`](pull-to-refresh.md) for news people ask for themselves.

## How it is made

`MinimalFollowEnd(…)`

- `required ScrollController controller`: The controller of the scroll view in `child`.
- `required Widget child`: The scroll view, with its newest row last.
- `GlobalKey<State<StatefulWidget>>? keepInView`: The key of a row that stays in view, such as the last question in a chat, so that a long answer is read from its start.
- `AlignmentGeometry alignment = Alignment.bottomCenter`: Where the button stands.
- `int newCount = 0`: How many rows are new since the reader scrolled away, for the button to show.
- `ValueChanged<bool>? onFollowingChanged`: Called with false when the list stops following its end, and with true when it follows it again.
- `String? semanticLabel`: The name of the button for a screen reader; `RawWidgetsLocalizations.followEndLabel` when null.
- `String Function(int)? newLabel`: Makes the label of the button from `newCount`; `RawWidgetsLocalizations.newCountLabel` when null.

Used with it: [`MinimalButton`](button.md).

## Read messages as they come

Receive a message: the list moves up to show it. Scroll up and receive two more: the list stays where you read, and the button says how many are new. Press it to go back to the newest.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
            child: MinimalFollowEnd(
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
          MinimalButton(
            onPressed: () => setState(() => messages++),
            child: const Text('Receive a message'),
          ),
        ],
      ),
    ),
  );
}
```

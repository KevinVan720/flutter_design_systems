# Followed list: `ExpressiveFollowEnd`

A followed list stays at its newest row while rows come in, and lets go as soon as the reader looks elsewhere in it. A button then leads back and counts what is new.

**Use it** for rows that keep coming at the end, such as a chat or a log.

**Use instead:**

- [`ExpressiveAnimatedRows`](animated-rows.md) for rows that come and go anywhere in a list.
- [`ExpressiveScrollArea`](scroll-area.md) for a list that stays as it is.
- [`ExpressiveRefreshIndicator`](pull-to-refresh.md) for news people ask for themselves.

## How it is made

`ExpressiveFollowEnd(…)`

- `required ScrollController controller`: The scroll controller of the list.
- `required Widget child`: The list.
- `GlobalKey<State<StatefulWidget>>? keepInView`: The key of the row that following doesn't push out of the view, the last question of a chat: a long answer is then read from its start.
- `AlignmentGeometry alignment = Alignment.bottomCenter`: Where the button stands over the list; its distance to the edges stays the same.
- `int newCount = 0`: How many rows came while the reader was elsewhere.
- `ValueChanged<bool>? onFollowingChanged`: Receives whether the list follows its end.
- `String? semanticLabel`: What a screen reader calls the button; null: `RawWidgetsLocalizations.followEndLabel`, in the reader's language.
- `String Function(int)? newLabel`: The words on the button for a count of new rows; null: `RawWidgetsLocalizations.newCountLabel`.

Used with it: [`ExpressiveFilledButton`](button.md).

## Read messages as they come

Receive a message: the list moves up to show it. Scroll up and receive two more: the list stays where you read, and the button says how many are new. Press it to go back to the newest.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
            child: ExpressiveFollowEnd(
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
          ExpressiveFilledButton(
            onPressed: () => setState(() => messages++),
            child: const Text('Receive a message'),
          ),
        ],
      ),
    ),
  );
}
```

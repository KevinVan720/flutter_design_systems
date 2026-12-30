# Followed list: `StudioFollowEnd`

A followed list stays at its newest row while rows come in, and lets go as soon as the reader looks elsewhere in it. A button then leads back and counts what is new.

**Use it** for rows that keep coming at the end, such as a chat or a log.

**Use instead:**

- [`StudioAnimatedRows`](animated-rows.md) for rows that come and go anywhere in a list.
- [`StudioScrollArea`](scroll-area.md) for a list that stays as it is.
- [`StudioPullToRefresh`](pull-to-refresh.md) for news people ask for themselves.

## How it is made

`StudioFollowEnd(…)`

- `required ScrollController controller`: The scroll controller of `child`.
- `required Widget child`: The list, with the newest row last.
- `GlobalKey<State<StatefulWidget>>? keepInView`: The key of a row that stays on the page, as the last question of a chat; the list then stops when that row is at the top.
- `AlignmentGeometry alignment = Alignment.bottomCenter`: Where the button stands over the list.
- `int newCount = 0`: How many rows came since the user scrolled away; 0 shows no number.
- `ValueChanged<bool>? onFollowingChanged`: Called with false when the user scrolls away from the end, and with true when the list follows it again.
- `String? semanticLabel`: The name of the button for a screen reader; null says it in the user's language.
- `String Function(int)? newLabel`: The label of the button for a number of new rows; null says it in the user's language.

Used with it: [`StudioButton`](button.md).

## Read messages as they come

Receive a message: the list moves up to show it. Scroll up and receive two more: the list stays where you read, and the button says how many are new. Press it to go back to the newest.

```dart
import 'package:studio_ui/studio_ui.dart';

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
            child: StudioFollowEnd(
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
          StudioButton.lit(
            const Text('Receive a message'),
            onPressed: () => setState(() => messages++),
          ),
        ],
      ),
    ),
  );
}
```

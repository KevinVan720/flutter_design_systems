# Followed list: `AntFollowEnd`

A followed list stays at its newest row while rows come in, and lets go as soon as the reader looks elsewhere in it. A button then leads back and counts what is new.

**Use it** for rows that keep coming at the end, such as a chat or a log.

**Use instead:**

- [`AntAnimatedRows`](animated-rows.md) for rows that come and go anywhere in a list.
- [`AntScrollArea`](scroll-area.md) for a list that stays as it is.
- [`AntRefreshIndicator`](pull-to-refresh.md) for news people ask for themselves.

## How it is made

`AntFollowEnd(…)`

- `required ScrollController controller`: The controller `child` scrolls on.
- `required Widget child`: Any vertical scroll view on `controller`, its newest row last.
- `GlobalKey<State<StatefulWidget>>? keepInView`: The key of a row that stays in view, such as the last question of a chat: the list stops following when that row is at the top, and follows again with the key of the next question. Null: the list always follows its end, as a log or a feed does.
- `AlignmentGeometry alignment = Alignment.bottomCenter`: Where the button stands over the list, as far from every edge. At `AlignmentDirectional.bottomEnd` it leaves the middle free, for rows with buttons of their own.
- `int newCount = 0`: How many rows came since the reader let go of the end (`onFollowingChanged`); 0 shows no count.
- `ValueChanged<bool>? onFollowingChanged`: Told when the list lets go of its end, and when it follows again.
- `String? semanticLabel`: What a screen reader calls the button; null: `RawWidgetsLocalizations.followEndLabel`, in the reader's language.
- `String Function(int)? newLabel`: The words on the button for a count of new rows; null: `RawWidgetsLocalizations.newCountLabel`.

Used with it: [`AntButton`](icon-button.md).

## Read messages as they come

Receive a message: the list moves up to show it. Scroll up and receive two more: the list stays where you read, and the button says how many are new. Press it to go back to the newest.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
            child: AntFollowEnd(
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
          AntButton(
            onPressed: () => setState(() => messages++),
            child: const Text('Receive a message'),
          ),
        ],
      ),
    ),
  );
}
```

# Followed list: `CyberdeckFollowEnd`

A followed list stays at its newest row while rows come in, and lets go as soon as the reader looks elsewhere in it. A button then leads back and counts what is new.

**Use it** for rows that keep coming at the end, such as a chat or a log.

**Use instead:**

- [`CyberdeckAnimatedRows`](animated-rows.md) for rows that come and go anywhere in a list.
- [`CyberdeckScrollArea`](scroll-area.md) for a list that stays as it is.
- [`CyberdeckRefreshIndicator`](pull-to-refresh.md) for news people ask for themselves.

## How it is made

`CyberdeckFollowEnd(…)`

- `required ScrollController controller`: The scroll controller of `child`.
- `required Widget child`: A vertical scroll view with its newest row at the end.
- `GlobalKey<State<StatefulWidget>>? keepInView`: The key of a row that must stay in view, such as the last question of a chat.
- `AlignmentGeometry alignment = Alignment.bottomCenter`: Where the button is.
- `int newCount = 0`: How many rows were added since the list stopped following; 0 shows no number.
- `ValueChanged<bool>? onFollowingChanged`: Called when the list stops or starts following its end.
- `String? semanticLabel`: The name of the button for a screen reader; null takes `RawWidgetsLocalizations.followEndLabel`, in the app's language.
- `String Function(int)? newLabel`: The label of the button for a number of new rows; null takes `RawWidgetsLocalizations.newCountLabel`.

Used with it: [`CyberdeckButton`](button.md).

## Read messages as they come

Receive a message: the list moves up to show it. Scroll up and receive two more: the list stays where you read, and the button says how many are new. Press it to go back to the newest.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
            child: CyberdeckFollowEnd(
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
          CyberdeckButton.primary(
            onPressed: () => setState(() => messages++),
            child: const Text('Receive a message'),
          ),
        ],
      ),
    ),
  );
}
```

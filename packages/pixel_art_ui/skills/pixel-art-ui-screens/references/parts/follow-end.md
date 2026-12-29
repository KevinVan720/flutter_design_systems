# Followed list: `PixelFollowEnd`

A followed list stays at its newest row while rows come in, and lets go as soon as the reader looks elsewhere in it. A button then leads back and counts what is new.

**Use it** for rows that keep coming at the end, such as a chat or a log.

**Use instead:**

- [`PixelAnimatedRows`](animated-rows.md) for rows that come and go anywhere in a list.
- [`PixelScrollArea`](scroll-area.md) for a list that stays as it is.
- [`PixelRefreshIndicator`](pull-to-refresh.md) for news people ask for themselves.

## How it is made

`PixelFollowEnd(…)`

- `required ScrollController controller`: The scroll controller of the list.
- `required Widget child`: The list.
- `GlobalKey<State<StatefulWidget>>? keepInView`: The key of the row that following doesn't push out of the view, the last question of a chat; the next question's key follows anew.
- `AlignmentGeometry alignment = Alignment.bottomCenter`: Where the button stands over the list; its distance to the edges stays the same.
- `int newCount = 0`: How many rows came while the reader was elsewhere.
- `ValueChanged<bool>? onFollowingChanged`: Receives whether the list follows its end.
- `String? semanticLabel`: What a screen reader calls the button; null: `RawWidgetsLocalizations.followEndLabel`, in the reader's language.
- `String Function(int)? newLabel`: The words on the button for a count of new rows; null: `RawWidgetsLocalizations.newCountLabel`.

Used with it: [`PixelButton`](button.md), [`PixelGrid`](drawn-in-pixels.md), [`PixelText`](drawn-in-pixels.md).

## Read messages as they come

Receive a message: the list moves up to show it. Scroll up and receive two more: the list stays where you read, and the button says how many are new. Press it to go back to the newest.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
        spacing: PixelGrid.of(context).art(6),
        children: [
          SizedBox(
            height: 180,
            child: PixelFollowEnd(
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
                  padding: EdgeInsets.symmetric(
                    vertical: PixelGrid.of(context).art(3),
                  ),
                  child: PixelText('Message ${i + 1}'),
                ),
              ),
            ),
          ),
          PixelButton.primary(
            onPressed: () => setState(() => messages++),
            child: const Text('Receive a message'),
          ),
        ],
      ),
    ),
  );
}
```

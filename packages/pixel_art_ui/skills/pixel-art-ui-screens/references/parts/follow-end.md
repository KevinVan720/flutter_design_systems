# Followed list: `PixelFollowEnd`

A followed list stays at its newest row while rows come in, and lets go as soon as the reader looks elsewhere in it. A button then leads back and counts what is new.

**Use it** for rows that keep coming at the end, such as a chat or a log.

**Use instead:**

- [`PixelAnimatedRows`](animated-rows.md) for rows that come and go anywhere in a list.
- [`PixelScrollArea`](scroll-area.md) for a list that stays as it is.
- [`PixelRefreshIndicator`](pull-to-refresh.md) for news people ask for themselves.

## How it is made

`PixelFollowEnd(…)`

- `required ScrollController controller`: The controller of the scroll view in `child`.
- `required Widget child`: A vertical scroll view with `controller`.
- `GlobalKey<State<StatefulWidget>>? keepInView`: The key of a row that must stay visible while rows are added, such as the last question in a chat.
- `AlignmentGeometry alignment = Alignment.bottomCenter`: Where the button stands.
- `int newCount = 0`: How many rows are new since the user scrolled away, shown on the button; 0 shows none.
- `ValueChanged<bool>? onFollowingChanged`: Called with whether the list stays at its end, when that changes.
- `String? semanticLabel`: The name of the button for a screen reader; `RawWidgetsLocalizations.followEndLabel` when null.
- `String Function(int)? newLabel`: Makes the label of the button from `newCount`; `RawWidgetsLocalizations.newCountLabel` when null.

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

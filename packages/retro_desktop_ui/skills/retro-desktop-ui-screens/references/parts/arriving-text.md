# Arriving text: `RetroDesktopArrivingText`

Arriving text shows words as they come in, without moving what is already there.

**Use it** for words that are still being spoken or written, such as live captions. Words that are ready when the page opens are plain text.

**Use instead:**

- [`RetroDesktopSkeleton`](skeleton.md) while nothing has come yet.
- [`RetroDesktopMessageBubble`](chat-bubble.md) for a message that arrives whole.

## How it is made

`RetroDesktopArrivingText(text, …)`

- `String text`: The text so far.
- `required bool done`: Whether the text is complete.
- `bool isNew = false`: Whether its beginning is typed in too, as in the next paragraph of such a text.
- `TextStyle? textStyle`: The text style, over the `DefaultTextStyle`.

`RetroDesktopArrivingText.rich(…)`: Shows `span`, which is all of it so far, for text with several styles or links. Also takes `InlineSpan span`. Without `text`.

Used with it: [`RetroDesktopButton`](button.md).

## Read live captions

Press Listen and read along. A word appears once it is whole, and the lines above it stay where they are.

```dart
import 'dart:async';
import 'dart:math';

import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class ReadCaptions extends StatefulWidget {
  const ReadCaptions({super.key});
  @override
  State<ReadCaptions> createState() => _ReadCaptionsState();
}

class _ReadCaptionsState extends State<ReadCaptions> {
  static const words =
      'The ferry leaves from pier four at ten past six. '
      'Please have your ticket ready, and keep to the left on the stairs.';
  Timer? speaker;
  int come = 0;

  void listen() {
    speaker?.cancel();
    setState(() => come = 0);
    speaker = Timer.periodic(const Duration(milliseconds: 160), (speaker) {
      setState(() => come = min(come + 6, words.length));
      if (come == words.length) speaker.cancel();
    });
  }

  @override
  void dispose() {
    speaker?.cancel();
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
          RetroDesktopArrivingText(
            words.substring(0, come),
            done: come == words.length,
          ),
          RetroDesktopButton(
            Text(come == 0 ? 'Listen' : 'Listen again'),
            onPressed: listen,
          ),
        ],
      ),
    ),
  );
}
```

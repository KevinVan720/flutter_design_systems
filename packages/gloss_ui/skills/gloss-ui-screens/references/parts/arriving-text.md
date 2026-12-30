# Arriving text: `GlossArrivingText`

Arriving text shows words as they come in, without moving what is already there.

**Use it** for words that are still being spoken or written, such as live captions. Words that are ready when the page opens are plain text.

**Use instead:**

- [`GlossSkeleton`](skeleton.md) while nothing has come yet.
- [`GlossMessageBubble`](chat-bubble.md) for a message that arrives whole.

## How it is made

`GlossArrivingText(text, …)`

- `String text`: The text so far.
- `required bool done`: Whether the text is complete.
- `bool isNew = false`: Whether the text it starts with appears as new, as in the next paragraph of an answer still being written.
- `TextStyle? textStyle`: The text's style, over the `DefaultTextStyle`.

`GlossArrivingText.rich(…)`: `span` as far as it has been written, for several styles, links or small widgets. Also takes `InlineSpan span`. Without `text`.

Used with it: [`GlossButton`](button.md).

## Read live captions

Press Listen and read along. A word appears once it is whole, and the lines above it stay where they are.

```dart
import 'dart:async';
import 'dart:math';

import 'package:gloss_ui/gloss_ui.dart';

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
          GlossArrivingText(
            words.substring(0, come),
            done: come == words.length,
          ),
          GlossButton.filled(
            onPressed: listen,
            child: Text(come == 0 ? 'Listen' : 'Listen again'),
          ),
        ],
      ),
    ),
  );
}
```

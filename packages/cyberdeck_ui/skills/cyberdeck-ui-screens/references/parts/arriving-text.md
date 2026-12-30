# Arriving text: `CyberdeckArrivingText`

Arriving text shows words as they come in, without moving what is already there.

**Use it** for words that are still being spoken or written, such as live captions. Words that are ready when the page opens are plain text.

**Use instead:**

- [`CyberdeckSkeleton`](skeleton.md) while nothing has come yet.
- [`CyberdeckMessageBubble`](chat-bubble.md) for a message that arrives whole.

## How it is made

`CyberdeckArrivingText(text, …)`

- `String text`: The text so far.
- `required bool done`: Whether the text is complete.
- `bool isNew = false`: Whether the text it starts with appears word by word too, as for the next paragraph of the same text.
- `TextStyle? textStyle`: The style of the text, over the `DefaultTextStyle`.

`CyberdeckArrivingText.rich(…)`: The text `span` so far, with styles, links or widgets in it. Also takes `InlineSpan span`. Without `text`.

Used with it: [`CyberdeckButton`](button.md).

## Read live captions

Press Listen and read along. A word appears once it is whole, and the lines above it stay where they are.

```dart
import 'dart:async';
import 'dart:math';

import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
          CyberdeckArrivingText(
            words.substring(0, come),
            done: come == words.length,
          ),
          CyberdeckButton.primary(
            onPressed: listen,
            child: Text(come == 0 ? 'Listen' : 'Listen again'),
          ),
        ],
      ),
    ),
  );
}
```

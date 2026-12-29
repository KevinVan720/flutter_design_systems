# Work mark: `BacklitWorkMark`

A work mark says how a piece of work stands: waiting, working, needs you, paused, done or failed. It is small enough for a list row, a timeline, a button or a tag.

**Use it** where several things go on beside each other, such as files being sent.

**Use instead:**

- [`BacklitProgressBar`](linear-progress.md) when it is known how much is left.
- [`BacklitStatusView`](status-view.md) when a part of the page could not be shown.
- [`BacklitTag`](tag.md) for a state that isn’t work, such as Draft or Paid.

## How it is made

`BacklitWorkMark(…)`

- `required BacklitWorkState state`: Waiting, working, needs you, paused, done or failed.
- `double size = 20`: The width and height of the mark.
- `String? semanticLabel`: What a screen reader says in place of the state; empty: nothing.

Used with it: [`BacklitButton`](button.md), [`BacklitListTile`](list-row.md).

## Watch an upload

One file is done, one failed and one waits. Try the failed one again and watch its mark change.

```dart
import 'dart:async';

import 'package:backlit_ui/backlit_ui.dart';

class WatchUpload extends StatefulWidget {
  const WatchUpload({super.key});
  @override
  State<WatchUpload> createState() => _WatchUploadState();
}

class _WatchUploadState extends State<WatchUpload> {
  Timer? upload;
  BacklitWorkState chapter = BacklitWorkState.failed;

  void tryAgain() {
    setState(() => chapter = BacklitWorkState.working);
    upload = Timer(
      const Duration(seconds: 2),
      () => setState(() => chapter = BacklitWorkState.done),
    );
  }

  @override
  void dispose() {
    upload?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const BacklitListTile(
            leading: BacklitWorkMark(state: BacklitWorkState.done),
            title: Text('cover.jpg'),
          ),
          BacklitListTile(
            leading: BacklitWorkMark(state: chapter),
            title: const Text('chapter.pdf'),
          ),
          const BacklitListTile(
            leading: BacklitWorkMark(state: BacklitWorkState.waiting),
            title: Text('index.pdf'),
          ),
          // Lines up with the rows.
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 14, top: 12),
            child: BacklitButton(
              onPressed: chapter == BacklitWorkState.failed ? tryAgain : null,
              child: const Text('Try again'),
            ),
          ),
        ],
      ),
    ),
  );
}
```

# Work mark: `WeTaskMark`

A work mark says how a piece of work stands: waiting, working, needs you, paused, done or failed. It is small enough for a list row, a timeline, a button or a tag.

**Use it** where several things go on beside each other, such as files being sent.

**Use instead:**

- [`WeProgressBar`](linear-progress.md) when it is known how much is left.
- [`WeStatusView`](status-view.md) when a part of the page could not be shown.
- [`WeTag`](tag.md) for a state that isn’t work, such as Draft or Paid.

## How it is made

`WeTaskMark(…)`

- `required WeTaskState state`: Where the work stands.
- `double size = 20`: Its side, at the reader's normal text size; it grows with the text.
- `String? semanticLabel`: What a screen reader hears; null: the state in words; empty: nothing.

Used with it: [`WeButton`](button.md), [`WeListTile`](list-row.md).

## Watch an upload

One file is done, one failed and one waits. Try the failed one again and watch its mark change.

```dart
import 'dart:async';

import 'package:we_design_ui/we_design_ui.dart';

class WatchUpload extends StatefulWidget {
  const WatchUpload({super.key});
  @override
  State<WatchUpload> createState() => _WatchUploadState();
}

class _WatchUploadState extends State<WatchUpload> {
  Timer? upload;
  WeTaskState chapter = WeTaskState.failed;

  void tryAgain() {
    setState(() => chapter = WeTaskState.working);
    upload = Timer(
      const Duration(seconds: 2),
      () => setState(() => chapter = WeTaskState.done),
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
          const WeListTile(
            leading: WeTaskMark(state: WeTaskState.done),
            title: Text('cover.jpg'),
          ),
          WeListTile(
            leading: WeTaskMark(state: chapter),
            title: const Text('chapter.pdf'),
          ),
          const WeListTile(
            leading: WeTaskMark(state: WeTaskState.waiting),
            title: Text('index.pdf'),
          ),
          // Lines up with the rows.
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 14, top: 12),
            child: WeButton(
              onPressed: chapter == WeTaskState.failed ? tryAgain : null,
              child: const Text('Try again'),
            ),
          ),
        ],
      ),
    ),
  );
}
```

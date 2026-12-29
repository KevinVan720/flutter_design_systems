# Work mark: `MinimalStatusIcon`

A work mark says how a piece of work stands: waiting, working, needs you, paused, done or failed. It is small enough for a list row, a timeline, a button or a tag.

**Use it** where several things go on beside each other, such as files being sent.

**Use instead:**

- [`MinimalLinearProgressIndicator`](linear-progress.md) when it is known how much is left.
- [`MinimalStatusView`](status-view.md) when a part of the page could not be shown.
- [`MinimalTag`](tag.md) for a state that isn’t work, such as Draft or Paid.

## How it is made

`MinimalStatusIcon(status, …)`

- `MinimalTaskStatus status`: The status it shows; of a mark for `work`, the one nearest to its state.
- `double? size`: Its size; null takes the style's `iconSize`, else 18.
- `VoidCallback? onPressed`: Makes the glyph a control; null leaves it a mark.
- `String? semanticLabel`: What a screen reader says in place of the state.
- `bool? checked`: Whether the control reads as checked; null takes `status == MinimalTaskStatus.done`.
- `FocusNode? focusNode`
- `bool autofocus = false`

`MinimalStatusIcon.work(…)`: The mark of work in the state `work`: a ring while it waits, the ring with its half disc turning while it works, two bars while it is paused, and a full disc with a question mark, a check or a cross cut out of it where it needs the reader, is done or has failed. Also takes `RawWorkState work`. Without `status`, `onPressed`, `checked`, `focusNode`, `autofocus`.

## Its pieces

`MinimalTaskStatus`: `backlog`, `todo`, `active`, `done`, `paused`, `cancelled`

Used with it: [`MinimalButton`](button.md), [`MinimalListTile`](list-row.md).

## Watch an upload

One file is done, one failed and one waits. Try the failed one again and watch its mark change.

```dart
import 'dart:async';

import 'package:minimal_ui/minimal_ui.dart';

class WatchUpload extends StatefulWidget {
  const WatchUpload({super.key});
  @override
  State<WatchUpload> createState() => _WatchUploadState();
}

class _WatchUploadState extends State<WatchUpload> {
  Timer? upload;
  RawWorkState chapter = RawWorkState.failed;

  void tryAgain() {
    setState(() => chapter = RawWorkState.working);
    upload = Timer(
      const Duration(seconds: 2),
      () => setState(() => chapter = RawWorkState.done),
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
        spacing: 12,
        children: [
          const MinimalListTile(
            leading: MinimalStatusIcon.work(RawWorkState.done),
            title: Text('cover.jpg'),
          ),
          MinimalListTile(
            leading: MinimalStatusIcon.work(chapter),
            title: const Text('chapter.pdf'),
          ),
          const MinimalListTile(
            leading: MinimalStatusIcon.work(RawWorkState.waiting),
            title: Text('index.pdf'),
          ),
          MinimalButton(
            onPressed: chapter == RawWorkState.failed ? tryAgain : null,
            child: const Text('Try again'),
          ),
        ],
      ),
    ),
  );
}
```

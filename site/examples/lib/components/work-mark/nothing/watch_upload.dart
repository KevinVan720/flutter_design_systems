import 'dart:async';

import 'package:nothing_ui/nothing_ui.dart';

class WatchUpload extends StatefulWidget {
  const WatchUpload({super.key});
  @override
  State<WatchUpload> createState() => _WatchUploadState();
}

class _WatchUploadState extends State<WatchUpload> {
  Timer? upload;
  NothingWorkState chapter = NothingWorkState.failed;

  void tryAgain() {
    setState(() => chapter = NothingWorkState.working);
    upload = Timer(
      const Duration(seconds: 2),
      () => setState(() => chapter = NothingWorkState.done),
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
          const NothingListTile(
            leading: NothingWorkMark(state: NothingWorkState.done),
            title: Text('cover.jpg'),
          ),
          NothingListTile(
            leading: NothingWorkMark(state: chapter),
            title: const Text('chapter.pdf'),
          ),
          const NothingListTile(
            leading: NothingWorkMark(state: NothingWorkState.waiting),
            title: Text('index.pdf'),
          ),
          // Lines up with the rows.
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 10),
            child: NothingButton(
              onPressed: chapter == NothingWorkState.failed ? tryAgain : null,
              child: const Text('Try again'),
            ),
          ),
        ],
      ),
    ),
  );
}

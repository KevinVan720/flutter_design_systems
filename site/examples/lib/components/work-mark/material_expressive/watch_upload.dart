import 'dart:async';

import 'package:material_expressive_ui/material_expressive_ui.dart';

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
          const ExpressiveListTile(
            leading: ExpressiveWorkMark(state: RawWorkState.done),
            title: Text('cover.jpg'),
          ),
          ExpressiveListTile(
            leading: ExpressiveWorkMark(state: chapter),
            title: const Text('chapter.pdf'),
          ),
          const ExpressiveListTile(
            leading: ExpressiveWorkMark(state: RawWorkState.waiting),
            title: Text('index.pdf'),
          ),
          ExpressiveFilledButton(
            onPressed: chapter == RawWorkState.failed ? tryAgain : null,
            child: const Text('Try again'),
          ),
        ],
      ),
    ),
  );
}

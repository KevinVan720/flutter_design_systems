import 'dart:async';

import 'package:terminal_ui/terminal_ui.dart';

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
          const TermListTile(
            leading: TermWorkMark(state: RawWorkState.done),
            title: Text('cover.jpg'),
          ),
          TermListTile(
            leading: TermWorkMark(state: chapter),
            title: const Text('chapter.pdf'),
          ),
          const TermListTile(
            leading: TermWorkMark(state: RawWorkState.waiting),
            title: Text('index.pdf'),
          ),
          TermButton.filled(
            onPressed: chapter == RawWorkState.failed ? tryAgain : null,
            label: const Text('Try again'),
          ),
        ],
      ),
    ),
  );
}

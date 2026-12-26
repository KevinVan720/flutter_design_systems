import 'dart:async';

import 'package:gloss_ui/gloss_ui.dart';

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
          const GlossListTile(
            leading: GlossWorkMark(state: RawWorkState.done),
            title: Text('cover.jpg'),
          ),
          GlossListTile(
            leading: GlossWorkMark(state: chapter),
            title: const Text('chapter.pdf'),
          ),
          const GlossListTile(
            leading: GlossWorkMark(state: RawWorkState.waiting),
            title: Text('index.pdf'),
          ),
          GlossButton.filled(
            onPressed: chapter == RawWorkState.failed ? tryAgain : null,
            child: const Text('Try again'),
          ),
        ],
      ),
    ),
  );
}

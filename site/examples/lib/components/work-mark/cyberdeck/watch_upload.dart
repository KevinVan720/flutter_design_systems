import 'dart:async';

import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
          const CyberdeckListTile(
            leading: CyberdeckWorkMark(state: RawWorkState.done),
            title: Text('cover.jpg'),
          ),
          CyberdeckListTile(
            leading: CyberdeckWorkMark(state: chapter),
            title: const Text('chapter.pdf'),
          ),
          const CyberdeckListTile(
            leading: CyberdeckWorkMark(state: RawWorkState.waiting),
            title: Text('index.pdf'),
          ),
          CyberdeckButton.primary(
            onPressed: chapter == RawWorkState.failed ? tryAgain : null,
            child: const Text('Try again'),
          ),
        ],
      ),
    ),
  );
}

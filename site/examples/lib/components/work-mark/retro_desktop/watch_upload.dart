import 'dart:async';

import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
          const RetroDesktopListTile(
            leading: RetroDesktopWorkMark(state: RawWorkState.done),
            title: Text('cover.jpg'),
          ),
          RetroDesktopListTile(
            leading: RetroDesktopWorkMark(state: chapter),
            title: const Text('chapter.pdf'),
          ),
          const RetroDesktopListTile(
            leading: RetroDesktopWorkMark(state: RawWorkState.waiting),
            title: Text('index.pdf'),
          ),
          RetroDesktopButton(
            const Text('Try again'),
            onPressed: chapter == RawWorkState.failed ? tryAgain : null,
          ),
        ],
      ),
    ),
  );
}

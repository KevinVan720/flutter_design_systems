import 'dart:async';

import 'package:pixel_art_ui/pixel_art_ui.dart';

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
        spacing: PixelGrid.of(context).art(6),
        children: [
          const PixelListTile(
            leading: PixelWorkMark(state: RawWorkState.done),
            title: Text('cover.jpg'),
          ),
          PixelListTile(
            leading: PixelWorkMark(state: chapter),
            title: const Text('chapter.pdf'),
          ),
          const PixelListTile(
            leading: PixelWorkMark(state: RawWorkState.waiting),
            title: Text('index.pdf'),
          ),
          PixelButton.primary(
            onPressed: chapter == RawWorkState.failed ? tryAgain : null,
            child: const Text('Try again'),
          ),
        ],
      ),
    ),
  );
}

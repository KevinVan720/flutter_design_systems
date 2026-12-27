import 'dart:async';

import 'package:northern_lights_ui/northern_lights_ui.dart';

class WatchUpload extends StatefulWidget {
  const WatchUpload({super.key});
  @override
  State<WatchUpload> createState() => _WatchUploadState();
}

class _WatchUploadState extends State<WatchUpload> {
  Timer? upload;
  AuroraWorkState chapter = AuroraWorkState.failed;

  void tryAgain() {
    setState(() => chapter = AuroraWorkState.working);
    upload = Timer(
      const Duration(seconds: 2),
      () => setState(() => chapter = AuroraWorkState.done),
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
          const AuroraListTile(
            leading: AuroraWorkMark(state: AuroraWorkState.done),
            title: Text('cover.jpg'),
          ),
          AuroraListTile(
            leading: AuroraWorkMark(state: chapter),
            title: const Text('chapter.pdf'),
          ),
          const AuroraListTile(
            leading: AuroraWorkMark(state: AuroraWorkState.waiting),
            title: Text('index.pdf'),
          ),
          // Lines up with the rows.
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 10),
            child: AuroraButton(
              onPressed: chapter == AuroraWorkState.failed ? tryAgain : null,
              child: const Text('Try again'),
            ),
          ),
        ],
      ),
    ),
  );
}

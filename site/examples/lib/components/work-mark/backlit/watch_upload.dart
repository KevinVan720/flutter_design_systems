import 'dart:async';

import 'package:backlit_ui/backlit_ui.dart';
import 'package:ui_core/ui_core.dart' show RawWorkState;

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
          const BacklitListTile(
            leading: BacklitWorkMark(state: RawWorkState.done),
            title: Text('cover.jpg'),
          ),
          BacklitListTile(
            leading: BacklitWorkMark(state: chapter),
            title: const Text('chapter.pdf'),
          ),
          const BacklitListTile(
            leading: BacklitWorkMark(state: RawWorkState.waiting),
            title: Text('index.pdf'),
          ),
          // Lines up with the rows.
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 14),
            child: BacklitButton(
              onPressed: chapter == RawWorkState.failed ? tryAgain : null,
              child: const Text('Try again'),
            ),
          ),
        ],
      ),
    ),
  );
}

import 'dart:async';

import 'package:backlit_ui/backlit_ui.dart';

class WatchUpload extends StatefulWidget {
  const WatchUpload({super.key});
  @override
  State<WatchUpload> createState() => _WatchUploadState();
}

class _WatchUploadState extends State<WatchUpload> {
  Timer? upload;
  BacklitWorkState chapter = BacklitWorkState.failed;

  void tryAgain() {
    setState(() => chapter = BacklitWorkState.working);
    upload = Timer(
      const Duration(seconds: 2),
      () => setState(() => chapter = BacklitWorkState.done),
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
            leading: BacklitWorkMark(state: BacklitWorkState.done),
            title: Text('cover.jpg'),
          ),
          BacklitListTile(
            leading: BacklitWorkMark(state: chapter),
            title: const Text('chapter.pdf'),
          ),
          const BacklitListTile(
            leading: BacklitWorkMark(state: BacklitWorkState.waiting),
            title: Text('index.pdf'),
          ),
          // Lines up with the rows.
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 14),
            child: BacklitButton(
              onPressed: chapter == BacklitWorkState.failed ? tryAgain : null,
              child: const Text('Try again'),
            ),
          ),
        ],
      ),
    ),
  );
}

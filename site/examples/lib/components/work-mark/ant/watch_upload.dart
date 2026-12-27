import 'dart:async';

import 'package:ant_design_ui/ant_design_ui.dart';

class WatchUpload extends StatefulWidget {
  const WatchUpload({super.key});
  @override
  State<WatchUpload> createState() => _WatchUploadState();
}

class _WatchUploadState extends State<WatchUpload> {
  Timer? upload;
  AntWorkState chapter = AntWorkState.failed;

  void tryAgain() {
    setState(() => chapter = AntWorkState.working);
    upload = Timer(
      const Duration(seconds: 2),
      () => setState(() => chapter = AntWorkState.done),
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
          const AntListItem(
            leading: AntWorkMark(state: AntWorkState.done),
            title: Text('cover.jpg'),
          ),
          AntListItem(
            leading: AntWorkMark(state: chapter),
            title: const Text('chapter.pdf'),
          ),
          const AntListItem(
            leading: AntWorkMark(state: AntWorkState.waiting),
            title: Text('index.pdf'),
          ),
          // Lines up with the rows.
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 10),
            child: AntButton(
              onPressed: chapter == AntWorkState.failed ? tryAgain : null,
              child: const Text('Try again'),
            ),
          ),
        ],
      ),
    ),
  );
}

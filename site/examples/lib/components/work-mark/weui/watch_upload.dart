import 'dart:async';

import 'package:we_design_ui/we_design_ui.dart';

class WatchUpload extends StatefulWidget {
  const WatchUpload({super.key});
  @override
  State<WatchUpload> createState() => _WatchUploadState();
}

class _WatchUploadState extends State<WatchUpload> {
  Timer? upload;
  WeTaskState chapter = WeTaskState.failed;

  void tryAgain() {
    setState(() => chapter = WeTaskState.working);
    upload = Timer(
      const Duration(seconds: 2),
      () => setState(() => chapter = WeTaskState.done),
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
        children: [
          const WeListTile(
            leading: WeTaskMark(state: WeTaskState.done),
            title: Text('cover.jpg'),
          ),
          WeListTile(
            leading: WeTaskMark(state: chapter),
            title: const Text('chapter.pdf'),
          ),
          const WeListTile(
            leading: WeTaskMark(state: WeTaskState.waiting),
            title: Text('index.pdf'),
          ),
          // Lines up with the rows.
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 14, top: 12),
            child: WeButton(
              onPressed: chapter == WeTaskState.failed ? tryAgain : null,
              child: const Text('Try again'),
            ),
          ),
        ],
      ),
    ),
  );
}

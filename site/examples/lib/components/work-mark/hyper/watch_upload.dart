import 'dart:async';

import 'package:hyper_ui/hyper_ui.dart';

class WatchUpload extends StatefulWidget {
  const WatchUpload({super.key});
  @override
  State<WatchUpload> createState() => _WatchUploadState();
}

class _WatchUploadState extends State<WatchUpload> {
  Timer? upload;
  HyperWorkState chapter = HyperWorkState.failed;

  void tryAgain() {
    setState(() => chapter = HyperWorkState.working);
    upload = Timer(
      const Duration(seconds: 2),
      () => setState(() => chapter = HyperWorkState.done),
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
          const HyperListTile(
            leading: HyperWorkMark(state: HyperWorkState.done),
            title: Text('cover.jpg'),
          ),
          HyperListTile(
            leading: HyperWorkMark(state: chapter),
            title: const Text('chapter.pdf'),
          ),
          const HyperListTile(
            leading: HyperWorkMark(state: HyperWorkState.waiting),
            title: Text('index.pdf'),
          ),
          // Lines up with the rows.
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 10),
            child: HyperButton(
              onPressed: chapter == HyperWorkState.failed ? tryAgain : null,
              child: const Text('Try again'),
            ),
          ),
        ],
      ),
    ),
  );
}

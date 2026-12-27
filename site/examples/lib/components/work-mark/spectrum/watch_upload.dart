import 'dart:async';

import 'package:spectrum_ui/spectrum_ui.dart';

class WatchUpload extends StatefulWidget {
  const WatchUpload({super.key});
  @override
  State<WatchUpload> createState() => _WatchUploadState();
}

class _WatchUploadState extends State<WatchUpload> {
  Timer? upload;
  SpectrumWorkState chapter = SpectrumWorkState.failed;

  void tryAgain() {
    setState(() => chapter = SpectrumWorkState.working);
    upload = Timer(
      const Duration(seconds: 2),
      () => setState(() => chapter = SpectrumWorkState.done),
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
          const SpectrumListTile(
            leading: SpectrumWorkMark(state: SpectrumWorkState.done),
            title: Text('cover.jpg'),
          ),
          SpectrumListTile(
            leading: SpectrumWorkMark(state: chapter),
            title: const Text('chapter.pdf'),
          ),
          const SpectrumListTile(
            leading: SpectrumWorkMark(state: SpectrumWorkState.waiting),
            title: Text('index.pdf'),
          ),
          // Lines up with the rows.
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 10),
            child: SpectrumButton(
              onPressed: chapter == SpectrumWorkState.failed ? tryAgain : null,
              child: const Text('Try again'),
            ),
          ),
        ],
      ),
    ),
  );
}

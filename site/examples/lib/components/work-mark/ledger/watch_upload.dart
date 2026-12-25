import 'dart:async';

import 'package:ledger_ui/ledger_ui.dart';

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
          const LedgerRow(
            leading: LedgerWorkMark(state: RawWorkState.done),
            title: Text('cover.jpg'),
          ),
          LedgerRow(
            leading: LedgerWorkMark(state: chapter),
            title: const Text('chapter.pdf'),
          ),
          const LedgerRow(
            leading: LedgerWorkMark(state: RawWorkState.waiting),
            title: Text('index.pdf'),
          ),
          LedgerButton.filled(
            const Text('Try again'),
            onPressed: chapter == RawWorkState.failed ? tryAgain : null,
          ),
        ],
      ),
    ),
  );
}

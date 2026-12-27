import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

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
        children: [
          GlassListSection(
            children: [
              const GlassListRow(
                leading: GlassWorkMark(state: RawWorkState.done),
                title: Text('cover.jpg'),
              ),
              GlassListRow(
                leading: GlassWorkMark(state: chapter),
                title: const Text('chapter.pdf'),
              ),
              const GlassListRow(
                leading: GlassWorkMark(state: RawWorkState.waiting),
                title: Text('index.pdf'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          GlassButton(
            onPressed: chapter == RawWorkState.failed ? tryAgain : null,
            child: const Text('Try again'),
          ),
        ],
      ),
    ),
  );
}

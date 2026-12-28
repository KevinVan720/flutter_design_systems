import 'package:we_design_ui/we_design_ui.dart';

class RetryFileList extends StatefulWidget {
  const RetryFileList({super.key});
  @override
  State<RetryFileList> createState() => _RetryFileListState();
}

class _RetryFileListState extends State<RetryFileList> {
  bool failed = true;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 380),
    child: SingleChildScrollView(
      child: failed
          ? WeStatusView(
              tone: WeTone.danger,
              title: const Text('Files unavailable'),
              message: const Text('The connection was interrupted.'),
              actions: [
                WeButton(
                  onPressed: () => setState(() => failed = false),
                  child: const Text('Retry'),
                ),
              ],
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Planning notes'),
                const SizedBox(height: 12),
                WeButton(
                  onPressed: () => setState(() => failed = true),
                  child: const Text('Reset example'),
                ),
              ],
            ),
    ),
  );
}

import 'package:backlit_ui/backlit_ui.dart';

class FileActions extends StatefulWidget {
  const FileActions({super.key});
  @override
  State<FileActions> createState() => _FileActionsState();
}

class _FileActionsState extends State<FileActions> {
  bool pinned = false;
  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      BacklitButton(
        onPressed: () => showBacklitActionSheet(
          context: context,
          title: const Text('File actions'),
          actions: [
            BacklitSheetAction(
              'Pin',
              onPressed: () => setState(() => pinned = true),
            ),
            BacklitSheetAction(
              'Unpin',
              onPressed: () => setState(() => pinned = false),
            ),
          ],
        ),
        child: const Text('File actions'),
      ),
      const SizedBox(height: 12),
      Text(pinned ? 'Pinned' : 'Unpinned'),
    ],
  );
}

import 'package:northern_lights_ui/northern_lights_ui.dart';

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
      AuroraButton(
        onPressed: () => showAuroraActionSheet(
          context: context,
          title: const Text('File actions'),
          actions: [
            AuroraSheetAction(
              'Pin',
              onPressed: () => setState(() => pinned = true),
            ),
            AuroraSheetAction(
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

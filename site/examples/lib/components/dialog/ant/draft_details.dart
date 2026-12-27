import 'package:ant_design_ui/ant_design_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});

  @override
  Widget build(BuildContext context) => AntButton(
    onPressed: () => showAntModal<void>(
      context: context,
      builder: (dialogContext) => AntModal(
        title: const Text('Draft details'),
        actions: [
          AntButton(
            type: AntButtonType.primary,
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Done'),
          ),
        ],
        child: const Text('Only visible to you until you publish'),
      ),
    ),
    child: const Text('View draft details'),
  );
}

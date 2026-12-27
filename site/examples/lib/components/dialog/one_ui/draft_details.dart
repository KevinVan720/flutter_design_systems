import 'package:one_design_ui/one_design_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});

  @override
  Widget build(BuildContext context) => OneButton.primary(
    onPressed: () => showOneDialog<void>(
      context: context,
      builder: (dialogContext) => OneDialog(
        title: const Text('Draft details'),
        content: const Text('Only visible to you until you publish'),
        actions: [
          OneButton.primary(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Done'),
          ),
        ],
      ),
    ),
    child: const Text('View draft details'),
  );
}

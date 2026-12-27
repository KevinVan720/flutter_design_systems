import 'package:spectrum_ui/spectrum_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});

  @override
  Widget build(BuildContext context) => SpectrumButton(
    onPressed: () => showSpectrumDialog<void>(
      context: context,
      builder: (dialogContext) => SpectrumDialog(
        title: const Text('Draft details'),
        content: const Text('Only visible to you until you publish'),
        actions: [
          SpectrumButton(
            variant: SpectrumButtonVariant.accent,
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Done'),
          ),
        ],
      ),
    ),
    child: const Text('View draft details'),
  );
}

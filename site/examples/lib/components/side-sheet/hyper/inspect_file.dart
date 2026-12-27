import 'package:hyper_design_ui/hyper_design_ui.dart';

class InspectFile extends StatelessWidget {
  const InspectFile({super.key});

  @override
  Widget build(BuildContext context) => HyperButton(
    onPressed: () => showHyperSideSheet<void>(
      context: context,
      title: const Text('File details'),
      builder: (_) => const HyperCard(
        child: Text('Owner: Mara Chen\nLast edited: 14 June'),
      ),
    ),
    child: const Text('File details'),
  );
}

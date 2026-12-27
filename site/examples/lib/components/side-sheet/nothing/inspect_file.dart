import 'package:nothing_ui/nothing_ui.dart';

class InspectFile extends StatelessWidget {
  const InspectFile({super.key});

  @override
  Widget build(BuildContext context) => NothingButton(
    onPressed: () => showNothingSideSheet<void>(
      context: context,
      title: const Text('File details'),
      builder: (_) => const Text('Owner: Mara Chen\nLast edited: 14 June'),
    ),
    child: const Text('File details'),
  );
}

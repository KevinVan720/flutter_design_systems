import 'package:nothing_ui/nothing_ui.dart';

class ReadSharingDetails extends StatelessWidget {
  const ReadSharingDetails({super.key});

  @override
  Widget build(BuildContext context) => NothingPopover(
    semanticLabel: 'Sharing details',
    builder: (_, anchor) => NothingButton(
      onPressed: anchor.toggle,
      child: const Text('Sharing details'),
    ),
    content: (_, close) =>
        const Text('Only invited people can read this file.'),
  );
}

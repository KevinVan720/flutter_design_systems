import 'package:northern_lights_ui/northern_lights_ui.dart';

class ReadSharingDetails extends StatelessWidget {
  const ReadSharingDetails({super.key});

  @override
  Widget build(BuildContext context) => AuroraPopover(
    semanticLabel: 'Sharing details',
    builder: (_, anchor) => AuroraButton(
      onPressed: anchor.toggle,
      child: const Text('Sharing details'),
    ),
    content: (_, close) =>
        const Text('Only invited people can read this file.'),
  );
}

import 'package:spectrum_ui/spectrum_ui.dart';

class ReadSharingDetails extends StatelessWidget {
  const ReadSharingDetails({super.key});

  @override
  Widget build(BuildContext context) => SpectrumPopover(
    semanticLabel: 'Sharing details',
    builder: (_, anchor) => SpectrumButton(
      onPressed: anchor.toggle,
      child: const Text('Sharing details'),
    ),
    content: (_, close) =>
        const Text('Only invited people can read this file.'),
  );
}

import 'package:spectrum_ui/spectrum_ui.dart';

class PinNote extends StatefulWidget {
  const PinNote({super.key});
  @override
  State<PinNote> createState() => _PinNoteState();
}

class _PinNoteState extends State<PinNote> {
  bool pinned = false;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: SpectrumCard(
        title: const Text('Route note'),
        description: const Text('Meet at the west entrance.'),
        footer: SpectrumButton(
          variant: SpectrumButtonVariant.secondary,
          onPressed: () => setState(() => pinned = !pinned),
          child: Text(pinned ? 'Unpin' : 'Pin'),
        ),
      ),
    ),
  );
}

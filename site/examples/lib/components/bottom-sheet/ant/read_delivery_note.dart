import 'package:ant_design_ui/ant_design_ui.dart';

class ReadDeliveryNote extends StatelessWidget {
  const ReadDeliveryNote({super.key});

  @override
  Widget build(BuildContext context) => AntButton(
    onPressed: () => showAntPopup<void>(
      context: context,
      semanticLabel: 'Delivery note',
      builder: (_) => const Padding(
        padding: EdgeInsets.fromLTRB(16, 16, 48, 32),
        child: Text('Leave the parcel at the side door.'),
      ),
    ),
    child: const Text('Delivery note'),
  );
}

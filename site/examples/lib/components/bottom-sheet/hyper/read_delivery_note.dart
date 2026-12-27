import 'package:hyper_design_ui/hyper_design_ui.dart';

class ReadDeliveryNote extends StatelessWidget {
  const ReadDeliveryNote({super.key});

  @override
  Widget build(BuildContext context) => HyperButton(
    onPressed: () => showHyperBottomSheet<void>(
      context: context,
      title: const Text('Delivery note'),
      builder: (_) =>
          const HyperCard(child: Text('Leave the parcel at the side door.')),
    ),
    child: const Text('Delivery note'),
  );
}

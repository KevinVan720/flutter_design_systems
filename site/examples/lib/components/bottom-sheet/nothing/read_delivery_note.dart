import 'package:nothing_ui/nothing_ui.dart';

class ReadDeliveryNote extends StatelessWidget {
  const ReadDeliveryNote({super.key});

  @override
  Widget build(BuildContext context) => NothingButton(
    onPressed: () => showNothingBottomSheet<void>(
      context: context,
      title: const Text('Delivery note'),
      builder: (_) => const Text('Leave the parcel at the side door.'),
    ),
    child: const Text('Delivery note'),
  );
}

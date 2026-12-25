import 'package:ledger_ui/ledger_ui.dart';

class PackBag extends StatefulWidget {
  const PackBag({super.key});
  @override
  State<PackBag> createState() => _PackBagState();
}

class _PackBagState extends State<PackBag> {
  final spare = ['Umbrella', 'Camera', 'Socks'];
  List<String> bag = ['Passport', 'Charger', 'Book'];

  void add() =>
      setState(() => bag = [bag.first, spare.removeLast(), ...bag.skip(1)]);

  void takeOut(String item) => setState(() {
    spare.add(item);
    bag = [...bag]..remove(item);
  });

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          LedgerAnimatedRows(
            items: bag,
            itemBuilder: (context, item) => LedgerRow(
              title: Text(item),
              subtitle: const Text('Take out'),
              onTap: () => takeOut(item),
            ),
          ),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              LedgerButton.filled(
                const Text('Add'),
                onPressed: spare.isEmpty || bag.isEmpty ? null : add,
              ),
              LedgerButton(
                const Text('Sort'),
                onPressed: () => setState(() => bag = [...bag]..sort()),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

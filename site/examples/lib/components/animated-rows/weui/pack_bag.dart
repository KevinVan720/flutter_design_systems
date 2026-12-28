import 'package:we_design_ui/we_design_ui.dart';

class PackBag extends StatefulWidget {
  const PackBag({super.key});
  @override
  State<PackBag> createState() => _PackBagState();
}

class _PackBagState extends State<PackBag> {
  final spare = ['Umbrella', 'Camera', 'Socks'];
  List<String> bag = ['Passport', 'Charger', 'Book'];

  void add() => setState(
    () => bag = [...bag.take(1), spare.removeLast(), ...bag.skip(1)],
  );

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
          WeListGroup(
            children: [
              WeAnimatedRows(
                items: bag,
                itemBuilder: (context, item) => WeListTile(
                  title: Text(item),
                  trailing: const Text('Take out'),
                  onTap: () => takeOut(item),
                ),
              ),
            ],
          ),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              WeButton(
                onPressed: spare.isEmpty ? null : add,
                child: const Text('Add'),
              ),
              WeButton(
                onPressed: () => setState(() => bag = [...bag]..sort()),
                child: const Text('Sort'),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

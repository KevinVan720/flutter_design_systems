import 'package:northern_lights_ui/northern_lights_ui.dart';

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
          AuroraAnimatedRows(
            items: bag,
            itemBuilder: (context, item) => AuroraListTile(
              title: Text(item),
              trailing: const Text('Take out'),
              onTap: () => takeOut(item),
            ),
          ),
          // Lines up with the text of the rows.
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 10),
            child: Wrap(
              spacing: 12,
              runSpacing: 8,
              children: [
                AuroraButton(
                  onPressed: spare.isEmpty ? null : add,
                  child: const Text('Add'),
                ),
                AuroraButton(
                  onPressed: () => setState(() => bag = [...bag]..sort()),
                  child: const Text('Sort'),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

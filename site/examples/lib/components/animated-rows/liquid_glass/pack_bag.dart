import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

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
        children: [
          GlassAnimatedRows(
            items: bag,
            // The page's colour, so that a row covers those it passes.
            background:
                MediaQuery.platformBrightnessOf(context) == Brightness.dark
                ? const Color(0xFF000000)
                : const Color(0xFFFFFFFF),
            itemBuilder: (context, item) => GlassListRow(
              title: Text(item),
              additionalInfo: const Text('Take out'),
              onTap: () => takeOut(item),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 12,
            runSpacing: 12,
            children: [
              GlassButton(
                onPressed: spare.isEmpty ? null : add,
                child: const Text('Add'),
              ),
              GlassButton(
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

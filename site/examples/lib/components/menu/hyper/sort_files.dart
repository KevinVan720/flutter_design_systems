import 'package:hyper_design_ui/hyper_design_ui.dart';

// A picture of the app's own: here the colours of an evening sky.
const evening = HyperBackdrop(
  shade: Color(0xFF3C4A80),
  picture: DecoratedBox(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF2B4380), Color(0xFF8A6A9E), Color(0xFFE3A07E)],
      ),
    ),
  ),
);

class SortFiles extends StatefulWidget {
  const SortFiles({super.key});
  @override
  State<SortFiles> createState() => _SortFilesState();
}

class _SortFilesState extends State<SortFiles> {
  String order = 'Name';
  @override
  Widget build(BuildContext context) => HyperScene(
    backdrop: evening,
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        HyperMenu(
          semanticLabel: 'Sort files',
          entries: [
            for (final sort in ['Name', 'Date'])
              HyperMenuEntry(
                label: sort,
                checked: order == sort,
                onPressed: () => setState(() => order = sort),
              ),
          ],
          builder: (_, anchor) => HyperButton(
            onPressed: anchor.toggle,
            child: const Text('Sort files'),
          ),
        ),
        const SizedBox(height: 12),
        Text('Sort order: $order'),
      ],
    ),
  );
}

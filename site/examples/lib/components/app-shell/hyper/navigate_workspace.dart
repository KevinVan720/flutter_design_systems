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

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});
  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0, notes = 0;

  @override
  Widget build(BuildContext context) => HyperScaffold(
    backdrop: evening,
    destinations: const [
      HyperDestination(icon: HyperIcon(HyperIcons.home), label: 'Home'),
      HyperDestination(icon: HyperIcon(HyperIcons.search), label: 'Search'),
    ],
    selectedIndex: selected,
    onDestinationSelected: (next) => setState(() => selected = next),
    floatingAction: HyperFloatingActionButton(
      icon: const HyperIcon(HyperIcons.add),
      semanticLabel: 'Add a note',
      onPressed: () => setState(() => notes++),
    ),
    body: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: 12,
      children: [
        Text(selected == 0 ? 'Home page' : 'Search page'),
        HyperCard(child: Text('Notes: $notes')),
      ],
    ),
  );
}

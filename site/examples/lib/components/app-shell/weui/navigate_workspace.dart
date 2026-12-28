import 'package:we_design_ui/we_design_ui.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});
  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => WeScaffold(
    header: const WeAvatar(initials: 'MC', semanticLabel: 'Mara Chen'),
    destinations: const [
      WeDestination(icon: WeIcon(WeIcons.home), label: 'Home'),
      WeDestination(icon: WeIcon(WeIcons.search), label: 'Search'),
    ],
    selectedIndex: selected,
    onDestinationSelected: (next) => setState(() => selected = next),
    body: Center(child: Text(selected == 0 ? 'Home page' : 'Search page')),
  );
}

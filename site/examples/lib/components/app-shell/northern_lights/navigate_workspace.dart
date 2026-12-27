import 'package:northern_lights_ui/northern_lights_ui.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});
  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => AuroraScaffold(
    header: const Text('Workspace'),
    destinations: const [
      AuroraDestination(icon: AuroraIcon(AuroraIcons.home), label: 'Home'),
      AuroraDestination(icon: AuroraIcon(AuroraIcons.search), label: 'Search'),
    ],
    selectedIndex: selected,
    onDestinationSelected: (next) => setState(() => selected = next),
    body: Center(child: Text(selected == 0 ? 'Home page' : 'Search page')),
  );
}

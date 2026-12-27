import 'package:spectrum_ui/spectrum_ui.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});
  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => SpectrumScaffold(
    header: const Text('Workspace'),
    destinations: const [
      SpectrumDestination(
        icon: SpectrumIcon(SpectrumIcons.home),
        label: 'Home',
      ),
      SpectrumDestination(
        icon: SpectrumIcon(SpectrumIcons.search),
        label: 'Search',
      ),
    ],
    selectedIndex: selected,
    onDestinationSelected: (next) => setState(() => selected = next),
    body: Center(child: Text(selected == 0 ? 'Home page' : 'Search page')),
  );
}

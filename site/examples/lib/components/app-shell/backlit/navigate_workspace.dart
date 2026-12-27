import 'package:backlit_ui/backlit_ui.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});
  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => BacklitScaffold(
    header: const Text('Workspace'),
    destinations: const [
      BacklitDestination(icon: BacklitIcon(BacklitIcons.home), label: 'Home'),
      BacklitDestination(
        icon: BacklitIcon(BacklitIcons.search),
        label: 'Search',
      ),
    ],
    selectedIndex: selected,
    onDestinationSelected: (next) => setState(() => selected = next),
    body: Center(child: Text(selected == 0 ? 'Home page' : 'Search page')),
  );
}

import 'package:nothing_ui/nothing_ui.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});
  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => NothingScaffold(
    header: const Text('Workspace'),
    destinations: const [
      NothingDestination(icon: NothingIcon(NothingIcons.home), label: 'Home'),
      NothingDestination(
        icon: NothingIcon(NothingIcons.search),
        label: 'Search',
      ),
    ],
    selectedIndex: selected,
    onDestinationSelected: (next) => setState(() => selected = next),
    body: Center(child: Text(selected == 0 ? 'Home page' : 'Search page')),
  );
}

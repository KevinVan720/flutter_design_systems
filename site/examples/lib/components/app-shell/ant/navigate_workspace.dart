import 'package:ant_design_ui/ant_design_ui.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});

  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  static const pages = [
    ('Home', AntIcon(AntIcons.homeOutlined)),
    ('Search', AntIcon(AntIcons.searchOutlined)),
  ];
  int selected = 0;

  void open(int page) => setState(() => selected = page);

  // A narrow window has the bars, a wider one the list at its side.
  @override
  Widget build(BuildContext context) => AntLayout(
    navBar: const AntNavBar(title: Text('Workspace')),
    sider: AntSider(
      child: AntMenu<int>(
        dark: true,
        value: selected,
        onChanged: open,
        items: [
          for (final (i, (name, icon)) in pages.indexed)
            AntMenuItem(value: i, label: name, icon: icon),
        ],
      ),
    ),
    tabBar: AntTabBar(
      selectedIndex: selected,
      onChanged: open,
      items: [
        for (final (name, icon) in pages)
          AntTabBarItem(label: name, icon: icon),
      ],
    ),
    child: Center(child: Text('${pages[selected].$1} page')),
  );
}

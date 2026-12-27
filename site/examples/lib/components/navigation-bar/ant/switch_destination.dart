import 'package:ant_design_ui/ant_design_ui.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});

  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(selected == 0 ? 'Home page' : 'Search page'),
      const SizedBox(height: 12),
      AntTabBar(
        selectedIndex: selected,
        onChanged: (next) => setState(() => selected = next),
        items: const [
          AntTabBarItem(label: 'Home', icon: AntIcon(AntIcons.homeOutlined)),
          AntTabBarItem(
            label: 'Search',
            icon: AntIcon(AntIcons.searchOutlined),
          ),
        ],
      ),
    ],
  );
}

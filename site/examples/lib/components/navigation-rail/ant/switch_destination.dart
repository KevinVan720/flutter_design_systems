import 'package:ant_design_ui/ant_design_ui.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});

  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  String selected = 'Home';

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 720),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AntSider(
          collapsed: true,
          child: AntMenu<String>(
            dark: true,
            collapsed: true,
            value: selected,
            onChanged: (next) => setState(() => selected = next),
            items: const [
              AntMenuItem(
                value: 'Home',
                label: 'Home',
                icon: AntIcon(AntIcons.homeOutlined),
              ),
              AntMenuItem(
                value: 'Search',
                label: 'Search',
                icon: AntIcon(AntIcons.searchOutlined),
              ),
            ],
          ),
        ),
        Expanded(child: Center(child: Text('$selected page'))),
      ],
    ),
  );
}

import 'package:backlit_ui/backlit_ui.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    BacklitDestination(icon: BacklitIcon(BacklitIcons.home), label: 'Home'),
    BacklitDestination(icon: BacklitIcon(BacklitIcons.search), label: 'Search'),
  ];

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 680),
    child: Column(
      children: [
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.topStart,
            child: Padding(
              padding: const EdgeInsetsDirectional.only(start: 28, top: 28),
              child: SizedBox(
                width: 200,
                child: BacklitNavigationRail(
                  extended: true,
                  destinations: destinations,
                  selectedIndex: selected,
                  onDestinationSelected: (next) =>
                      setState(() => selected = next),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(selected == 0 ? 'Home page' : 'Search page'),
      ],
    ),
  );
}

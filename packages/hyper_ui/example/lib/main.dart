import 'package:hyper_ui/hyper_ui.dart';

void main() => runApp(const Example());

/// Two places with a floating bar: a page with a card to press, some rows and
/// a setting, and the look's levers.
class Example extends StatefulWidget {
  /// The example.
  const Example({super.key});

  @override
  State<Example> createState() => _ExampleState();
}

class _ExampleState extends State<Example> {
  int place = 0;
  bool reminders = true;
  double hours = 20;
  HyperGive give = HyperGive.both;

  @override
  Widget build(BuildContext context) => HyperApp(
    title: 'Hyper',
    feel: HyperFeel(give: give),
    home: HyperScaffold(
      destinations: const [
        HyperDestination(
          icon: HyperIcon(HyperIcons.home),
          sideIcon: HyperIcon(HyperIcons.homeOutline),
          label: 'Today',
        ),
        HyperDestination(
          icon: HyperIcon(HyperIcons.settings),
          label: 'Settings',
        ),
      ],
      selectedIndex: place,
      onDestinationSelected: (index) => setState(() => place = index),
      body: place == 0 ? today() : settings(),
    ),
  );

  Widget page(String title, List<Widget> children) => Builder(
    builder: (context) => CustomScrollView(
      slivers: [
        HyperSliverAppBar(title: Text(title)),
        SliverPadding(
          padding: EdgeInsets.fromLTRB(
            12,
            0,
            12,
            MediaQuery.paddingOf(context).bottom + 16,
          ),
          sliver: SliverList.separated(
            itemCount: children.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (_, index) => children[index],
          ),
        ),
      ],
    ),
  );

  Widget today() => page('Today', [
    HyperCard(
      onTap: () => setState(() => place = 1),
      child: Text('${hours.round()} hours this week'),
    ),
    const HyperListGroup(
      header: Text('Tasks'),
      children: [
        HyperListTile(
          title: Text('Proof the studio map'),
          subtitle: Text('Open studio'),
          trailing: Text('45 min'),
        ),
        HyperListTile(
          title: Text('Edit the walking route'),
          subtitle: Text('Field guide'),
          trailing: Text('1 h 30 min'),
        ),
      ],
    ),
  ]);

  Widget settings() => page('Settings', [
    HyperListGroup(
      children: [
        HyperListTile(
          title: const Text('Reminders'),
          trailing: HyperSwitch(
            value: reminders,
            semanticLabel: 'Reminders',
            onChanged: (on) => setState(() => reminders = on),
          ),
        ),
      ],
    ),
    HyperField(
      labelText: 'Hours a week',
      mergeSemantics: false,
      child: HyperSlider(
        value: hours,
        min: 5,
        max: 40,
        divisions: 7,
        semanticLabel: 'Hours a week',
        label: '${hours.round()}',
        onChanged: (value) => setState(() => hours = value),
      ),
    ),
    HyperField(
      labelText: 'A card under a finger',
      mergeSemantics: false,
      child: HyperSegmentedButton<HyperGive>(
        expanded: true,
        semanticLabel: 'A card under a finger',
        segments: const [
          HyperSegment(value: HyperGive.both, label: 'Sinks and tilts'),
          HyperSegment(value: HyperGive.none, label: 'Stays'),
        ],
        value: give,
        onChanged: (value) => setState(() => give = value),
      ),
    ),
  ]);
}

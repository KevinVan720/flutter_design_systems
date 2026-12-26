import 'package:one_design_ui/one_design_ui.dart';

void main() => runApp(const Example());

/// Two places with a floating bar: a page with a card and some tasks, and one
/// with a few settings.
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
  bool tall = true;

  @override
  Widget build(BuildContext context) => OneApp(
    title: 'One UI',
    feel: OneFeel(headroom: tall ? null : 0),
    home: OneScaffold(
      destinations: const [
        OneDestination(
          icon: OneIcon(OneIcons.homeOutline),
          selectedIcon: OneIcon(OneIcons.home),
          label: 'Today',
        ),
        OneDestination(
          icon: OneIcon(OneIcons.settingsOutline),
          selectedIcon: OneIcon(OneIcons.settings),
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
        OneSliverAppBar(title: Text(title)),
        SliverPadding(
          padding: EdgeInsets.fromLTRB(
            10,
            0,
            10,
            MediaQuery.paddingOf(context).bottom + 16,
          ),
          sliver: SliverList.separated(
            itemCount: children.length,
            separatorBuilder: (_, _) => const SizedBox(height: 20),
            itemBuilder: (_, index) => children[index],
          ),
        ),
      ],
    ),
  );

  Widget today() => page('Today', [
    OneCard(
      onTap: () => setState(() => place = 1),
      child: Text('${hours.round()} hours this week'),
    ),
    const OneListGroup(
      header: Text('Tasks'),
      children: [
        OneListTile(
          title: Text('Proof the studio map'),
          subtitle: Text('Open studio'),
          trailing: Text('45 min'),
        ),
        OneListTile(
          title: Text('Edit the walking route'),
          subtitle: Text('Field guide'),
          trailing: Text('1 h 30 min'),
        ),
      ],
    ),
  ]);

  Widget settings() => page('Settings', [
    OneListGroup(
      children: [
        OneListTile(
          title: const Text('Reminders'),
          trailing: OneSwitch(
            value: reminders,
            semanticLabel: 'Reminders',
            onChanged: (on) => setState(() => reminders = on),
          ),
        ),
        OneListTile(
          title: const Text('Large title'),
          subtitle: const Text('Brings the page down to the thumb'),
          trailing: OneSwitch(
            value: tall,
            semanticLabel: 'Large title',
            onChanged: (on) => setState(() => tall = on),
          ),
        ),
      ],
    ),
    OneCard(
      child: OneField(
        labelText: 'Hours a week',
        mergeSemantics: false,
        child: OneSlider(
          value: hours,
          min: 5,
          max: 40,
          divisions: 7,
          semanticLabel: 'Hours a week',
          label: '${hours.round()}',
          onChanged: (value) => setState(() => hours = value),
        ),
      ),
    ),
  ]);
}

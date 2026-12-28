import 'package:we_design_ui/we_design_ui.dart';

void main() => runApp(const Example());

/// A page with a running task, a few settings and one button.
class Example extends StatefulWidget {
  /// The example.
  const Example({super.key});

  @override
  State<Example> createState() => _ExampleState();
}

class _ExampleState extends State<Example> {
  bool running = true;
  bool reminders = true;
  String project = 'studio';

  @override
  Widget build(BuildContext context) => WeApp(
    title: 'Hours',
    theme: WeThemeData.light(),
    darkTheme: WeThemeData.dark(),
    home: CustomScrollView(
      slivers: [
        const WeSliverAppBar(title: 'Hours'),
        WeSliverPage(
          sliver: SliverList.list(
            children: [
              WeListGroup(
                header: const Text('Today'),
                children: [
                  WeListTile(
                    title: const Text('Studio map'),
                    subtitle: Text(running ? 'Running since 9:12' : 'Stopped'),
                    trailing: const Text('3:42'),
                  ),
                  WeSelect<String>(
                    labelText: 'Project',
                    items: const [
                      WeSelectItem(value: 'studio', label: 'Open studio'),
                      WeSelectItem(value: 'guide', label: 'Field guide'),
                    ],
                    value: project,
                    onChanged: (next) => setState(() => project = next),
                  ),
                  WeListTile.toggle(
                    title: const Text('Reminders'),
                    value: reminders,
                    onChanged: (on) => setState(() => reminders = on),
                  ),
                ],
              ),
              const SizedBox(height: 48),
              Center(
                child: WeButton.primary(
                  onPressed: () => setState(() => running = !running),
                  child: Text(running ? 'Stop' : 'Start'),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

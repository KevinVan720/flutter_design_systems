import 'package:nothing_ui/nothing_ui.dart';

void main() => runApp(const Example());

/// A page with a running task, a few settings and the theme's own choices.
class Example extends StatefulWidget {
  /// The example.
  const Example({super.key});

  @override
  State<Example> createState() => _ExampleState();
}

class _ExampleState extends State<Example> {
  bool running = true;
  bool reminders = true;
  NothingFigures figures = NothingFigures.dots;

  @override
  Widget build(BuildContext context) => NothingApp(
    title: 'Hours',
    theme: NothingThemeData.light(figures: figures),
    darkTheme: NothingThemeData.dark(figures: figures),
    home: Builder(builder: page),
  );

  Widget page(BuildContext context) {
    final theme = NothingTheme.of(context);
    final text = theme.textTheme;
    return CustomScrollView(
      slivers: [
        const NothingSliverAppBar(title: 'Today'),
        SliverPadding(
          padding: const EdgeInsets.all(12),
          sliver: SliverList.list(
            children: [
              NothingCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 16,
                  children: [
                    Text('Studio map', style: text.body),
                    Text('3:42', style: text.figure),
                    NothingButton.accent(
                      onPressed: () => setState(() => running = !running),
                      child: Text(running ? 'Stop' : 'Start'),
                    ),
                  ],
                ),
              ),
              const NothingSectionHeader(title: Text('Settings')),
              NothingListGroup(
                children: [
                  NothingListTile(
                    title: const Text('Reminders'),
                    subtitle: const Text('Fifteen minutes before'),
                    trailing: NothingSwitch(
                      semanticLabel: 'Reminders',
                      value: reminders,
                      onChanged: (on) => setState(() => reminders = on),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: NothingSegmentedButton<NothingFigures>(
                      expanded: true,
                      semanticLabel: 'Figures',
                      segments: const [
                        NothingSegment(
                          value: NothingFigures.dots,
                          label: 'Dots',
                        ),
                        NothingSegment(
                          value: NothingFigures.plain,
                          label: 'Plain',
                        ),
                      ],
                      value: figures,
                      onChanged: (next) => setState(() => figures = next),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

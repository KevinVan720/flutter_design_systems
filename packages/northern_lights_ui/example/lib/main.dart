import 'package:northern_lights_ui/northern_lights_ui.dart';

void main() => runApp(const Example());

/// A page with one lit button, a running panel and a switch for the light.
class Example extends StatefulWidget {
  /// The example.
  const Example({super.key});

  @override
  State<Example> createState() => _ExampleState();
}

class _ExampleState extends State<Example> {
  AuroraEffects effects = AuroraEffects.full;
  bool running = true;
  bool reminders = true;

  @override
  Widget build(BuildContext context) => AuroraApp(
    title: 'Northern Lights',
    theme: AuroraThemeData.light(),
    darkTheme: AuroraThemeData.dark(),
    effects: effects,
    home: Builder(builder: page),
  );

  Widget page(BuildContext context) {
    final text = AuroraTheme.of(context).textTheme;
    return SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                AuroraCard(
                  running: running,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Studio map', style: text.title),
                      Text(
                        running ? 'Recording time' : 'Stopped',
                        style: text.secondary,
                      ),
                      const SizedBox(height: 40),
                      AuroraButton.primary(
                        onPressed: () => setState(() => running = !running),
                        child: Text(running ? 'Stop' : 'Start'),
                      ),
                    ],
                  ),
                ),
                AuroraCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 16,
                    children: [
                      const AuroraTextField(labelText: 'Notes'),
                      AuroraSwitch(
                        label: const Text('Reminders'),
                        value: reminders,
                        onChanged: (on) => setState(() => reminders = on),
                      ),
                      AuroraSegmentedButton<AuroraEffects>(
                        expanded: true,
                        semanticLabel: 'Light',
                        segments: const [
                          AuroraSegment(
                            value: AuroraEffects.full,
                            label: 'Full',
                          ),
                          AuroraSegment(
                            value: AuroraEffects.quiet,
                            label: 'Quiet',
                          ),
                          AuroraSegment(
                            value: AuroraEffects.plain,
                            label: 'Plain',
                          ),
                        ],
                        value: effects,
                        onChanged: (v) => setState(() => effects = v),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

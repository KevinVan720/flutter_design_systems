import 'package:backlit_ui/backlit_ui.dart';

void main() => runApp(const Example());

/// A page with a running card, a field, a switch and a choice of how much light.
class Example extends StatefulWidget {
  /// The example.
  const Example({super.key});

  @override
  State<Example> createState() => _ExampleState();
}

class _ExampleState extends State<Example> {
  BacklitEffects effects = BacklitEffects.full;
  bool running = true;
  bool reminders = true;

  @override
  Widget build(BuildContext context) => BacklitApp(
    title: 'Backlit',
    theme: BacklitThemeData.light(),
    darkTheme: BacklitThemeData.dark(),
    effects: effects,
    home: Builder(builder: page),
  );

  Widget page(BuildContext context) {
    final text = BacklitTheme.of(context).textTheme;
    return SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 40,
              children: [
                BacklitCard(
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
                      BacklitButton.primary(
                        onPressed: () => setState(() => running = !running),
                        child: Text(running ? 'Stop' : 'Start'),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 24,
                  children: [
                    const BacklitTextField(labelText: 'Notes'),
                    BacklitSwitch(
                      label: const Text('Reminders'),
                      value: reminders,
                      onChanged: (on) => setState(() => reminders = on),
                    ),
                    BacklitSegmentedButton<BacklitEffects>(
                      expanded: true,
                      semanticLabel: 'Light',
                      segments: const [
                        BacklitSegment(
                          value: BacklitEffects.full,
                          label: 'Full',
                        ),
                        BacklitSegment(
                          value: BacklitEffects.quiet,
                          label: 'Quiet',
                        ),
                        BacklitSegment(
                          value: BacklitEffects.plain,
                          label: 'Plain',
                        ),
                      ],
                      value: effects,
                      onChanged: (v) => setState(() => effects = v),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

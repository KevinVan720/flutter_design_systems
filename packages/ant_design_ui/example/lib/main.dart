import 'package:ant_design_ui/ant_design_ui.dart';

void main() => runApp(const Example());

/// The settings of one film: its name, its stage and who may watch it.
class Example extends StatefulWidget {
  /// The example.
  const Example({super.key});

  @override
  State<Example> createState() => _ExampleState();
}

class _ExampleState extends State<Example> {
  String stage = 'review';
  bool link = true;

  @override
  Widget build(BuildContext context) => AntApp(
    title: 'Harbour film',
    theme: AntThemeData.light(),
    darkTheme: AntThemeData.dark(),
    home: Builder(builder: page),
  );

  Future<void> delete(BuildContext context) async {
    final sure = await showAntConfirm(
      context: context,
      title: const Text('Delete the film?'),
      content: const Text('Its comments and versions go with it.'),
      okLabel: 'Delete',
      cancelLabel: 'Cancel',
      danger: true,
    );
    if (sure != true || !context.mounted) return;
    showAntMessage(context, const Text('The film is deleted'));
  }

  Widget page(BuildContext context) => SafeArea(
    child: Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: AntCard(
            title: const Text('Harbour film'),
            child: AntForm(
              children: [
                const AntInput(labelText: 'Name'),
                AntSelect<String>(
                  labelText: 'Stage',
                  value: stage,
                  options: const [
                    AntSelectOption(value: 'cut', label: 'Cutting'),
                    AntSelectOption(value: 'review', label: 'Review'),
                    AntSelectOption(value: 'done', label: 'Done'),
                  ],
                  onChanged: (next) => setState(() => stage = next),
                ),
                Row(
                  children: [
                    const Expanded(
                      child: ExcludeSemantics(
                        child: Text('Anyone with the link can watch'),
                      ),
                    ),
                    AntSwitch(
                      semanticLabel: 'Anyone with the link can watch',
                      value: link,
                      onChanged: (on) => setState(() => link = on),
                    ),
                  ],
                ),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    AntButton(
                      type: AntButtonType.primary,
                      onPressed: () => showAntMessage(
                        context,
                        const Text('The film is saved'),
                        type: AntMessageType.success,
                      ),
                      child: const Text('Save'),
                    ),
                    AntButton(
                      danger: true,
                      onPressed: () => delete(context),
                      child: const Text('Delete'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

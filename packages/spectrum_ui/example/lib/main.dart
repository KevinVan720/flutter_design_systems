import 'package:spectrum_ui/spectrum_ui.dart';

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
  Widget build(BuildContext context) => SpectrumApp(
    title: 'Harbour film',
    theme: SpectrumThemeData.light(),
    darkTheme: SpectrumThemeData.dark(),
    home: Builder(builder: page),
  );

  Future<void> delete(BuildContext context) async {
    final sure = await showSpectrumAlert(
      context: context,
      builder: (context) => const SpectrumAlertDialog(
        variant: SpectrumAlertVariant.destructive,
        title: Text('Delete the film?'),
        content: Text('Its comments and versions go with it.'),
        cancelLabel: 'Cancel',
        actionLabel: 'Delete',
      ),
    );
    if (sure != true || !context.mounted) return;
    showSpectrumToast(context, const Text('The film is deleted'));
  }

  Widget page(BuildContext context) {
    final type = SpectrumTheme.of(context).textTheme;
    return SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 24,
              children: [
                Text('Harbour film', style: type.heading.l),
                const SpectrumTextField(labelText: 'Name'),
                SpectrumPicker<String>(
                  labelText: 'Stage',
                  value: stage,
                  items: const [
                    SpectrumPickerItem(value: 'cut', label: 'Cutting'),
                    SpectrumPickerItem(value: 'review', label: 'Review'),
                    SpectrumPickerItem(value: 'done', label: 'Done'),
                  ],
                  onChanged: (next) => setState(() => stage = next),
                ),
                SpectrumSwitch(
                  label: const Text('Anyone with the link can watch'),
                  value: link,
                  onChanged: (on) => setState(() => link = on),
                ),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    SpectrumButton(
                      variant: SpectrumButtonVariant.accent,
                      onPressed: () => showSpectrumToast(
                        context,
                        const Text('The film is saved'),
                        variant: SpectrumToastVariant.positive,
                      ),
                      child: const Text('Save'),
                    ),
                    SpectrumButton(
                      variant: SpectrumButtonVariant.negative,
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
    );
  }
}

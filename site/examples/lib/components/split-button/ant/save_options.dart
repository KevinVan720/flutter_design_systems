import 'package:ant_design_ui/ant_design_ui.dart';

class SaveOptions extends StatefulWidget {
  const SaveOptions({super.key});

  @override
  State<SaveOptions> createState() => _SaveOptionsState();
}

class _SaveOptionsState extends State<SaveOptions> {
  String result = 'Unsaved draft';

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      // Two buttons joined into one: the second opens the other actions.
      AntCompact(
        children: [
          AntButton(
            onPressed: () => setState(() => result = 'Draft saved'),
            child: const Text('Save'),
          ),
          AntDropdown(
            alignEnd: true,
            semanticLabel: 'Save options',
            items: [
              AntDropdownItem(
                label: 'Save a copy',
                onPressed: () => setState(() => result = 'Copy saved'),
              ),
            ],
            builder: (_, menu) => AntButton.icon(
              icon: const AntIcon(AntIcons.downOutlined),
              semanticLabel: 'Save options',
              onPressed: menu.toggle,
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Text(result),
    ],
  );
}

import 'package:ant_design_ui/ant_design_ui.dart';

class FormatNote extends StatefulWidget {
  const FormatNote({super.key});

  @override
  State<FormatNote> createState() => _FormatNoteState();
}

class _FormatNoteState extends State<FormatNote> {
  bool bold = false;
  bool italic = false;
  bool underline = false;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      AntToolbar(
        semanticLabel: 'Text formatting',
        children: [
          AntButton.icon(
            type: bold ? AntButtonType.primary : AntButtonType.text,
            icon: const AntIcon(AntIcons.boldOutlined),
            semanticLabel: 'Bold',
            onPressed: () => setState(() => bold = !bold),
          ),
          AntButton.icon(
            type: italic ? AntButtonType.primary : AntButtonType.text,
            icon: const AntIcon(AntIcons.italicOutlined),
            semanticLabel: 'Italic',
            onPressed: () => setState(() => italic = !italic),
          ),
          AntButton.icon(
            type: underline ? AntButtonType.primary : AntButtonType.text,
            icon: const AntIcon(AntIcons.underlineOutlined),
            semanticLabel: 'Underline',
            onPressed: () => setState(() => underline = !underline),
          ),
          const AntToolbarDivider(),
          AntButton(
            type: AntButtonType.text,
            onPressed: () => setState(() => bold = italic = underline = false),
            child: const Text('Clear formatting'),
          ),
        ],
      ),
      const SizedBox(height: 16),
      Text(
        'Pack the tent before Friday.',
        style: TextStyle(
          fontWeight: bold ? FontWeight.w700 : null,
          fontStyle: italic ? FontStyle.italic : null,
          decoration: underline ? TextDecoration.underline : null,
        ),
      ),
    ],
  );
}

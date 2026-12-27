import 'package:spectrum_ui/spectrum_ui.dart';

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
      SpectrumToolbar(
        semanticLabel: 'Text formatting',
        children: [
          SpectrumToggleButton.icon(
            icon: const SpectrumIcon(SpectrumIcons.textBold),
            semanticLabel: 'Bold',
            quiet: true,
            isSelected: bold,
            onChanged: (on) => setState(() => bold = on),
          ),
          SpectrumToggleButton.icon(
            icon: const SpectrumIcon(SpectrumIcons.textItalic),
            semanticLabel: 'Italic',
            quiet: true,
            isSelected: italic,
            onChanged: (on) => setState(() => italic = on),
          ),
          SpectrumToggleButton.icon(
            icon: const SpectrumIcon(SpectrumIcons.textUnderline),
            semanticLabel: 'Underline',
            quiet: true,
            isSelected: underline,
            onChanged: (on) => setState(() => underline = on),
          ),
          const SpectrumToolbarDivider(),
          SpectrumActionButton(
            quiet: true,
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

import 'package:ant_design_ui/ant_design_ui.dart';

class ChooseInk extends StatefulWidget {
  const ChooseInk({super.key});
  @override
  State<ChooseInk> createState() => _ChooseInkState();
}

class _ChooseInkState extends State<ChooseInk> {
  Color color = const Color(0xff32628c);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 320),
    child: SingleChildScrollView(
      child: AntColorPicker(
        semanticLabel: 'Ink',
        showText: true,
        value: color,
        onChanged: (next) => setState(() => color = next),
      ),
    ),
  );
}

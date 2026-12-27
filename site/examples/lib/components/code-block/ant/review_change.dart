import 'package:ant_design_ui/ant_design_ui.dart';

class ReviewChange extends StatelessWidget {
  const ReviewChange({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: AntCodeBlock.lines(
        const [
          AntCodeLine('void main() {', number: 1),
          AntCodeLine("  print('Hello');", change: AntLineChange.removed),
          AntCodeLine("  print('Good morning');", change: AntLineChange.added),
          AntCodeLine('}'),
        ],
        label: 'main.dart',
        lineNumbers: true,
      ),
    ),
  );
}

import 'package:we_design_ui/we_design_ui.dart';

class ReviewChange extends StatelessWidget {
  const ReviewChange({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: WeCodeBlock.lines(
        const [
          WeCodeLine('void main() {', number: 1),
          WeCodeLine("  print('Hello');", change: WeLineChange.removed),
          WeCodeLine("  print('Good morning');", change: WeLineChange.added),
          WeCodeLine('}'),
        ],
        label: 'main.dart',
        lineNumbers: true,
      ),
    ),
  );
}

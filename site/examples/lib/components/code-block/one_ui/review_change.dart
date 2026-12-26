import 'package:one_design_ui/one_design_ui.dart';

class ReviewChange extends StatelessWidget {
  const ReviewChange({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: OneCodeBlock.lines(
        const [
          OneCodeLine('void main() {', number: 1),
          OneCodeLine("  print('Hello');", change: OneLineChange.removed),
          OneCodeLine(
            "  print('Good morning');",
            change: OneLineChange.added,
          ),
          OneCodeLine('}'),
        ],
        label: 'main.dart',
        lineNumbers: true,
      ),
    ),
  );
}

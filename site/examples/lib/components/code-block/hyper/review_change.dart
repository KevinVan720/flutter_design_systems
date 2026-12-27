import 'package:hyper_design_ui/hyper_design_ui.dart';

class ReviewChange extends StatelessWidget {
  const ReviewChange({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: HyperCodeBlock.lines(
        const [
          HyperCodeLine('void main() {', number: 1),
          HyperCodeLine("  print('Hello');", change: HyperLineChange.removed),
          HyperCodeLine(
            "  print('Good morning');",
            change: HyperLineChange.added,
          ),
          HyperCodeLine('}'),
        ],
        label: 'main.dart',
        lineNumbers: true,
      ),
    ),
  );
}

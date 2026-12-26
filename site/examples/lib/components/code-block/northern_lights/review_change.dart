import 'package:northern_lights_ui/northern_lights_ui.dart';

class ReviewChange extends StatelessWidget {
  const ReviewChange({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: AuroraCodeBlock.lines(
        const [
          AuroraCodeLine('void main() {', number: 1),
          AuroraCodeLine("  print('Hello');", change: AuroraLineChange.removed),
          AuroraCodeLine(
            "  print('Good morning');",
            change: AuroraLineChange.added,
          ),
          AuroraCodeLine('}'),
        ],
        label: 'main.dart',
        lineNumbers: true,
      ),
    ),
  );
}

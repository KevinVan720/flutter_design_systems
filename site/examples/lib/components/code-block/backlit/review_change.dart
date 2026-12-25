import 'package:backlit_ui/backlit_ui.dart';

class ReviewChange extends StatelessWidget {
  const ReviewChange({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: BacklitCodeBlock.lines(
        const [
          BacklitCodeLine('void main() {', number: 1),
          BacklitCodeLine(
            "  print('Hello');",
            change: BacklitLineChange.removed,
          ),
          BacklitCodeLine(
            "  print('Good morning');",
            change: BacklitLineChange.added,
          ),
          BacklitCodeLine('}'),
        ],
        label: 'main.dart',
        lineNumbers: true,
      ),
    ),
  );
}

import 'package:nothing_ui/nothing_ui.dart';

class ReviewChange extends StatelessWidget {
  const ReviewChange({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: NothingCodeBlock.lines(
        const [
          NothingCodeLine('void main() {', number: 1),
          NothingCodeLine(
            "  print('Hello');",
            change: NothingLineChange.removed,
          ),
          NothingCodeLine(
            "  print('Good morning');",
            change: NothingLineChange.added,
          ),
          NothingCodeLine('}'),
        ],
        label: 'main.dart',
        lineNumbers: true,
      ),
    ),
  );
}

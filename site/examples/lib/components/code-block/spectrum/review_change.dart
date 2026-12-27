import 'package:spectrum_ui/spectrum_ui.dart';

class ReviewChange extends StatelessWidget {
  const ReviewChange({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: SpectrumCodeBlock.lines(
        const [
          SpectrumCodeLine('void main() {', number: 1),
          SpectrumCodeLine(
            "  print('Hello');",
            change: SpectrumLineChange.removed,
          ),
          SpectrumCodeLine(
            "  print('Good morning');",
            change: SpectrumLineChange.added,
          ),
          SpectrumCodeLine('}'),
        ],
        label: 'main.dart',
        lineNumbers: true,
      ),
    ),
  );
}

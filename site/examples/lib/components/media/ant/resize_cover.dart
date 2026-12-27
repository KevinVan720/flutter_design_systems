import 'package:ant_design_ui/ant_design_ui.dart';

class ResizeCover extends StatefulWidget {
  const ResizeCover({super.key});

  @override
  State<ResizeCover> createState() => _ResizeCoverState();
}

class _ResizeCoverState extends State<ResizeCover> {
  bool square = false;

  @override
  Widget build(BuildContext context) {
    final aspect = square ? 1.0 : 16 / 9;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 440),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 156,
              child: AspectRatio(
                aspectRatio: aspect,
                child: AntImage(
                  semanticLabel: 'Route guide cover',
                  images: [
                    RawViewerImage.builder(
                      (_) => const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Color(0xFFBFDDEE), Color(0xFF1F5C73)],
                          ),
                        ),
                      ),
                      size: Size(900 * aspect, 900),
                      title: 'Route guide',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            AntButton(
              onPressed: () => setState(() => square = !square),
              child: Text(square ? 'Wide cover' : 'Square cover'),
            ),
          ],
        ),
      ),
    );
  }
}

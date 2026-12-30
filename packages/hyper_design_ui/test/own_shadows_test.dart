// The shadows a style gives a piece are drawn without a blur, which costs a phone's
// browser passes of its own in every frame.
import 'package:flutter_test/flutter_test.dart';
import 'package:hyper_design_ui/hyper_design_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';

void main() {
  for (final (name, smooth, fill) in const [
    ('round', 0.0, Color(0xFFFFFFFF)),
    ('eased', HyperFace.soft, Color(0xFFFFFFFF)),
    ('half clear', 0.0, Color(0x80FFFFFF)),
  ]) {
    testWidgets('a $name piece blurs none of its shadows', (tester) async {
      await tester.pumpWidget(
        HyperApp(
          theme: HyperThemeData.light(),
          home: Center(
            child: SizedBox(
              width: 120,
              height: 40,
              child: HyperSurface(
                face: HyperFace(
                  fill: fill,
                  radius: 12,
                  smooth: smooth,
                  shadows: const [
                    BoxShadow(
                      color: Color(0x40000000),
                      blurRadius: 12,
                      spreadRadius: 2,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 1));
      expect(
        find.byType(HyperSurface),
        paints..something((method, _) => method == #drawVertices),
      );
      expect(
        await tester.runDesignCheck(
          const DesignBlurCheck(label: 'Hyper', mostOnWeb: 0),
        ),
        hasNoDesignProblems,
      );
      await tester.pumpWidget(const SizedBox());
    });
  }
}

// The shadows of a raised piece are drawn without a blur and without a layer: both cost
// a phone's browser passes of their own, in every frame.
import 'package:flutter_test/flutter_test.dart';
import 'package:hyper_design_ui/hyper_design_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';

void main() {
  testWidgets('a raised piece blurs nothing and lays nothing apart', (
    tester,
  ) async {
    await tester.pumpWidget(
      HyperApp(
        theme: HyperThemeData.light(),
        home: const Center(
          child: SizedBox(
            width: 240,
            height: 120,
            child: HyperSurface(
              face: HyperFace(fill: Color(0xFFFFFFFF), lift: HyperLift.low),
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
      find.byType(HyperSurface),
      isNot(paints..something((method, _) => method == #saveLayer)),
    );
    expect(
      await tester.runDesignCheck(
        const DesignBlurCheck(label: 'HyperOS', mostOnWeb: 0),
      ),
      hasNoDesignProblems,
    );
    await tester.pumpWidget(const SizedBox());
  });
}

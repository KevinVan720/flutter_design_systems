// The hair of shadow round a raised piece is one a phone draws quickly.
import 'package:flutter_test/flutter_test.dart';
import 'package:hyper_design_ui/hyper_design_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';

void main() {
  testWidgets('the hair of shadow round a raised piece is not too fine', (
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
      paints..something((method, arguments) => _blur(arguments) != null),
    );
    expect(
      await tester.runDesignCheck(const DesignBlurCheck(label: 'HyperOS')),
      hasNoDesignProblems,
    );
    await tester.pumpWidget(const SizedBox());
  });
}

MaskFilter? _blur(List<dynamic> arguments) =>
    arguments.whereType<Paint>().firstOrNull?.maskFilter;

import 'package:ant_design_ui/ant_design_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

void main() {
  testWidgets('a grey stays as strong while its light goes through it', (
    tester,
  ) async {
    await show(
      tester,
      const ColoredBox(
        color: Color(0xFFFFFFFF),
        child: AntSkeleton.block(width: 200, height: 40),
      ),
      settle: false,
    );
    final greys = <int>{};
    for (var i = 0; i < 14; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      final color = await pixel(
        tester,
        tester.getCenter(find.byType(AntSkeleton)),
      );
      greys.add((color.r * 255).round());
    }
    // From 6 % of black to 15 % and back.
    expect(greys.reduce((a, b) => a > b ? a : b), closeTo(240, 1));
    expect(greys.reduce((a, b) => a < b ? a : b), closeTo(217, 6));
  });
}

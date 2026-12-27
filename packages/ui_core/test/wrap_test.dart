// RawWrap: the gaps count in the width and the height it says it wants.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

const _box = SizedBox.square(dimension: 20);

void main() {
  Future<Size> size(WidgetTester tester, Widget child) async {
    await tester.pumpWidget(harness(Center(child: child)));
    return tester.getSize(find.byWidget(child));
  }

  testWidgets('three children and two gaps stay on one line', (tester) async {
    const children = [_box, _box, _box];
    expect(
      await size(
        tester,
        const IntrinsicWidth(child: RawWrap(spacing: 4, children: children)),
      ),
      const Size(68, 20),
    );
    // Flutter's own: when this fails, RawWrap has done its work.
    expect(
      await size(
        tester,
        const IntrinsicWidth(child: Wrap(spacing: 4, children: children)),
      ),
      const Size(60, 40),
    );
  });

  testWidgets('down as across', (tester) async {
    expect(
      await size(
        tester,
        const IntrinsicHeight(
          child: RawWrap(
            direction: Axis.vertical,
            spacing: 4,
            children: [_box, _box, _box],
          ),
        ),
      ),
      const Size(20, 68),
    );
  });

  testWidgets('none and one child have no gap', (tester) async {
    expect(
      await size(tester, const IntrinsicWidth(child: RawWrap(spacing: 4))),
      Size.zero,
    );
    expect(
      await size(
        tester,
        const IntrinsicWidth(child: RawWrap(spacing: 4, children: [_box])),
      ),
      const Size(20, 20),
    );
  });

  testWidgets('it follows a new spacing', (tester) async {
    for (final spacing in [4.0, 10.0]) {
      final child = IntrinsicWidth(
        child: RawWrap(spacing: spacing, children: const [_box, _box]),
      );
      expect(await size(tester, child), Size(40 + spacing, 20));
    }
  });
}

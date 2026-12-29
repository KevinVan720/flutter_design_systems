// The focus ring has the corners of what it goes round: a style's own shape's as
// far out as the ring runs, and square ones round a square part. A switch has the
// corners of a check's box.
import 'package:civic_ui/civic_ui.dart';
import 'package:civic_ui/src/civic/parts/paint.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart' show RawCornerBorder;
import 'package:ui_core_test/ui_core_test.dart';

Future<void> _page(
  WidgetTester tester,
  CivicThemeData theme,
  List<Widget> parts,
) async {
  await tester.pumpWidget(
    CivicApp(
      debugShowCheckedModeBanner: false,
      theme: theme,
      home: Center(
        child: SizedBox(
          width: 320,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 24,
            children: parts,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  for (final (name, shape) in const [
    ('square', RoundedRectangleBorder()),
    (
      'rounded',
      RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(20)),
      ),
    ),
    (
      'cut',
      BeveledRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(10)),
      ),
    ),
  ]) {
    testWidgets('a focus ring round a $name part has its corners', (
      tester,
    ) async {
      final style = CivicStyle.from(shape: shape);
      await _page(
        tester,
        CivicThemeData.light().copyWith(
          textFieldStyle: style,
          selectStyle: style,
          switchStyle: style,
        ),
        [
          const CivicTextField(labelText: 'Name'),
          CivicSelect(
            labelText: 'County',
            value: 'Kent',
            onChanged: (_) {},
            items: const [CivicSelectItem(value: 'Kent', label: 'Kent')],
          ),
          CivicSwitch(labelText: 'Letters', value: true, onChanged: (_) {}),
        ],
      );
      expect(
        await tester.runDesignCheck(const DesignEdgeShapeCheck()),
        hasNoDesignProblems,
      );
    });
  }

  testWidgets('a switch is as round as a check in the same theme', (
    tester,
  ) async {
    Future<OutlinedBorder?> track(double small) async {
      final own = CivicThemeData.light();
      await _page(
        tester,
        own.copyWith(
          shapeScheme: own.shapeScheme.copyWith(
            corners: own.shapeScheme.corners.copyWith(small: small),
          ),
        ),
        [CivicSwitch(labelText: 'Letters', value: true, onChanged: (_) {})],
      );
      return [
        for (final paint in tester.widgetList<CustomPaint>(
          find.byType(CustomPaint),
        ))
          if (paint.painter case final CivicWellPainter well)
            well.shape as OutlinedBorder?,
      ].single;
    }

    expect(await track(4), isNull);
    final round = await track(10) as RawCornerBorder?;
    expect(round?.borderRadius, BorderRadius.circular(9));
  });
}

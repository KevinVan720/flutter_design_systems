// What the theme says once: how round a split button and a prompt field are.
import 'package:flutter_test/flutter_test.dart';
import 'package:spectrum_ui/spectrum_ui.dart';

import 'support.dart';

List<SpectrumFace> _faces(WidgetTester tester) => [
  for (final surface in tester.widgetList<SpectrumSurface>(
    find.byType(SpectrumSurface),
  ))
    surface.face,
];

void main() {
  testWidgets('a split button has the corners of a button', (tester) async {
    final split = SpectrumSplitButton(
      label: 'Export',
      onPressed: () {},
      actions: [SpectrumSplitAction(label: 'As a table', onPressed: () {})],
    );
    await show(tester, split);
    final height = tester.getSize(find.byType(SpectrumSurface).first).height;
    List<BorderRadius?> corners() => [
      for (final face in _faces(tester)) face.corners,
    ];
    BorderRadius left(double radius) =>
        BorderRadius.horizontal(left: Radius.circular(radius));
    BorderRadius right(double radius) =>
        BorderRadius.horizontal(right: Radius.circular(radius));
    expect(corners(), [left(height / 2), right(height / 2)]);
    await show(
      tester,
      split,
      theme: SpectrumThemeData.light(corners: const SpectrumCorners(button: 8)),
    );
    expect(corners(), [left(8), right(8)]);
  });

  for (final compact in [false, true]) {
    testWidgets(
      'a ${compact ? 'compact' : 'large'} prompt field is as round as '
      'the theme\'s panels',
      (tester) async {
        final field = SpectrumPromptField(
          isCompact: compact,
          sendLabel: 'Send',
          onSubmitted: (_) {},
        );
        // The corner of its light, and what shows close to its box's corner.
        Future<(double, Color)> look(double? panel) async {
          await show(
            tester,
            field,
            theme: panel == null
                ? null
                : SpectrumThemeData.light(
                    corners: SpectrumCorners(panel: panel),
                  ),
          );
          final light = find
              .descendant(
                of: find.byType(SpectrumPromptField),
                matching: find.byWidgetPredicate(
                  (widget) => widget is ClipRRect && widget.clipper != null,
                ),
              )
              .first;
          final clip = tester
              .widget<ClipRRect>(light)
              .clipper!
              .getClip(tester.getSize(light));
          final corner = tester.getTopLeft(find.byType(SpectrumPromptField));
          return (
            clip.tlRadiusX,
            await pixel(tester, corner + const Offset(3, 3)),
          );
        }

        final (round, page) = await look(null);
        expect(round, compact ? 16 : 24);
        final (square, light) = await look(4);
        expect(square, compact ? 4 : 6);
        expect(light, isNot(page));
        // Round ends at most.
        final height = tester.getSize(find.byType(SpectrumPromptField)).height;
        final (ends, _) = await look(double.infinity);
        expect(ends, (height - (compact ? 0 : 12)) / 2);
      },
    );
  }
}

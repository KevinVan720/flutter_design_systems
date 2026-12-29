// What the theme says once for every button and every corner: which buttons have
// an edge alone, and how round a split button and a prompt field are.
import 'package:flutter_test/flutter_test.dart';
import 'package:spectrum_ui/spectrum_ui.dart';

import 'support.dart';

const _first = {
  SpectrumButtonVariant.primary,
  SpectrumButtonVariant.secondary,
  SpectrumButtonVariant.negative,
};

List<SpectrumFace> _faces(WidgetTester tester) => [
  for (final surface in tester.widgetList<SpectrumSurface>(
    find.byType(SpectrumSurface),
  ))
    surface.face,
];

void main() {
  final outlined = SpectrumThemeData.light(outlinedButtons: _first);

  for (final variant in SpectrumButtonVariant.values) {
    testWidgets('${variant.name}: the theme says whether it is filled', (
      tester,
    ) async {
      Future<bool> hasEdge(
        SpectrumThemeData? theme, [
        SpectrumFillStyle? own,
      ]) async {
        await show(
          tester,
          SpectrumButton(
            onPressed: () {},
            variant: variant,
            fillStyle: own,
            child: const Text('Publish'),
          ),
          theme: theme,
        );
        return _faces(tester).single.line != null;
      }

      expect(await hasEdge(null), isFalse);
      expect(await hasEdge(outlined), _first.contains(variant));
      // What a button says itself goes before the theme.
      expect(await hasEdge(outlined, SpectrumFillStyle.fill), isFalse);
      expect(
        await hasEdge(null, SpectrumFillStyle.outline),
        variant != SpectrumButtonVariant.premium &&
            variant != SpectrumButtonVariant.genai,
      );
    });
  }

  testWidgets('a split button follows the theme in both halves', (
    tester,
  ) async {
    Widget split([SpectrumFillStyle? own]) => SpectrumSplitButton(
      label: 'Export',
      fillStyle: own,
      onPressed: () {},
      actions: [SpectrumSplitAction(label: 'As a table', onPressed: () {})],
    );
    await show(tester, split());
    expect(_faces(tester).map((face) => face.line), everyElement(isNull));
    await show(tester, split(), theme: outlined);
    expect(_faces(tester), hasLength(2));
    expect(_faces(tester).map((face) => face.line), everyElement(isNotNull));
    await show(tester, split(SpectrumFillStyle.fill), theme: outlined);
    expect(_faces(tester).map((face) => face.line), everyElement(isNull));
  });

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

  testWidgets('the button that sends is filled in every theme', (tester) async {
    final text = TextEditingController(text: 'Where is the cut?');
    addTearDown(text.dispose);
    await show(
      tester,
      SpectrumPromptField(
        controller: text,
        sendLabel: 'Send',
        onSubmitted: (_) {},
      ),
      theme: outlined,
    );
    expect(_faces(tester).last.line, isNull);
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

  test('a theme keeps which buttons have an edge alone', () {
    final plain = SpectrumThemeData.light();
    expect(plain.outlinedButtons, isEmpty);
    expect(plain.copyWith(outlinedButtons: _first), outlined);
    expect(plain.copyWith(outlinedButtons: _first).hashCode, outlined.hashCode);
    expect(outlined, isNot(plain));
    expect(outlined.copyWith().outlinedButtons, _first);
    expect(
      SpectrumThemeData.dark(outlinedButtons: _first).outlinedButtons,
      _first,
    );
    expect(
      SpectrumThemeData.lerp(plain, outlined, 0.7).outlinedButtons,
      _first,
    );
  });
}

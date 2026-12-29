// A scale's fullMaxRadius is the most a full step's cut reaches, in every
// control a style gives it; a radio's diamond is one whatever the scale says.
// Read with round corners: a cut reaches further along its sides.
import 'package:cyberdeck_ui/cyberdeck_parts.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ui_core_test/round_ends.dart';

const _full = CyberdeckStyle(
  corners: WidgetStatePropertyAll(RawCorners.all(RawCorner.full)),
);

void _tap() {}

CyberdeckThemeData _theme(double? most, [RawCornerStyle? style]) =>
    CyberdeckThemeData.light().copyWith(
      shapeScheme: cyberdeckShapeScheme.copyWith(
        corners: RawCornerScale(
          style: style ?? RawCornerStyle.round,
          extraSmall: 0,
          small: 0,
          medium: 0,
          large: 0,
          extraLarge: 0,
          fullMaxRadius: most,
        ),
      ),
    );

Widget _app(CyberdeckThemeData theme, Widget home) => CyberdeckApp(
  key: UniqueKey(),
  theme: theme,
  home: Align(alignment: Alignment.topLeft, child: home),
);

void main() {
  testRoundEnds(
    app: (most, home) => _app(_theme(most), home),
    ends: {
      'a button with full corners': () => const CyberdeckButton(
        style: _full,
        onPressed: _tap,
        child: Text('Save'),
      ),
      'an icon button with full corners': () => const CyberdeckIconButton(
        icon: Icon(LucideIcons.plus),
        semanticLabel: 'Add',
        style: _full,
        onPressed: _tap,
      ),
      'a chip with full corners': () => CyberdeckChip(
        label: const Text('Saved'),
        selected: true,
        style: _full,
        onSelected: (_) {},
      ),
      'a tag with full corners': () =>
          const CyberdeckTag(label: Text('Draft'), style: _full),
      'a text field with full corners': () =>
          const CyberdeckTextField(labelText: 'Title', style: _full),
    },
  );

  testWidgets("a corner's reach is at most its border's maxRadius", (
    tester,
  ) async {
    const size = Size(120, 48);
    for (final (most, reach) in [(null, 24.0), (6.0, 6.0), (0.0, 0.0)]) {
      final corners = _theme(most, RawCornerStyle.bevel).shapeScheme.corners;
      final border = corners.border(RawCorner.full);
      for (final drawn in [border, CyberdeckCutBorder.from(border)]) {
        expect(
          cyberdeckCornerRadii(drawn, size, TextDirection.ltr),
          BorderRadius.circular(reach),
        );
      }
    }
  });
}

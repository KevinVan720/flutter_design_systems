// A scale's fullMaxRadius is the most a round end reaches: in a chip, round by
// itself, and in every control a style gives the full step. A lamp, a switch, a
// progress bar and a person's picture stay as they are.
import 'package:appliance_ui/appliance_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/round_ends.dart';

const _full = ApplianceStyle(
  corners: WidgetStatePropertyAll(RawCorners.all(RawCorner.full)),
);

void _tap() {}

/// Appliance with every corner square but the full step's, and square lamps: a
/// round one is round by nature.
ApplianceThemeData _theme(double? most) => ApplianceThemeData.light().copyWith(
  lamp: const ApplianceLampStyle(form: ApplianceLampForm.square),
  shapeScheme: RawShapeScheme(
    corners: RawCornerScale(
      extraSmall: 0,
      small: 0,
      medium: 0,
      large: 0,
      extraLarge: 0,
      fullMaxRadius: most,
    ),
  ),
);

Widget _app(ApplianceThemeData theme, Widget home) => ApplianceApp(
  key: UniqueKey(),
  theme: theme,
  home: Align(alignment: Alignment.topLeft, child: home),
);

void main() {
  testRoundEnds(
    app: (most, home) => _app(_theme(most), home),
    ends: {
      'a chip': () => ApplianceChip(
        const Text('Vegan'),
        selected: true,
        onSelected: (_) {},
      ),
      'a button with full corners': () => const ApplianceButton(
        style: _full,
        onPressed: _tap,
        child: Text('Save'),
      ),
      'an icon button with full corners': () => const ApplianceIconButton(
        icon: Icon(LucideIcons.search),
        semanticLabel: 'Search',
        style: _full,
        onPressed: _tap,
      ),
      'a tag with full corners': () =>
          const ApplianceTag(Text('In stock'), style: _full),
      'a segmented button with full corners': () =>
          ApplianceSegmentedButton<int>(
            semanticLabel: 'View',
            style: _full,
            segments: const [
              ApplianceSegment(value: 0, label: Text('Grid')),
              ApplianceSegment(value: 1, label: Text('List')),
            ],
            value: 0,
            onChanged: (_) {},
          ),
      'a text field with full corners': () =>
          const ApplianceTextField(labelText: 'Full name', style: _full),
      "a button with the scale's own border": () => Builder(
        builder: (context) => ApplianceButton(
          style: ApplianceButton.styleFrom(
            shape: ApplianceTheme.of(context).shapeScheme.corners
                .border(RawCorner.full),
          ),
          onPressed: _tap,
          child: const Text('Save'),
        ),
      ),
    },
    always: {
      'a switch': () => ApplianceSwitch(
        value: true,
        semanticLabel: 'Updates',
        onChanged: (_) {},
      ),
      'a progress bar': () => const ApplianceProgressBar(
        value: .5,
        height: 12,
        semanticLabel: 'Upload',
      ),
      "a person's picture": () => const ApplianceAvatar(name: 'Ana Ruiz'),
    },
  );

  testWidgets('a count in its window is square in a square theme', (
    tester,
  ) async {
    await tester.pumpWidget(_app(_theme(0), const ApplianceBadge(Text('12'))));
    await tester.pumpAndSettle();
    expect(
      find.byType(ApplianceBadge),
      paints..everything(
        (method, arguments) =>
            method != #drawRRect || (arguments.first as RRect).tlRadiusX == 0,
      ),
    );
  });

  testWidgets("a latching key's lamp stands clear of a round corner, however "
      'its style names it', (tester) async {
    Future<Offset> lamp(ApplianceStyle style) async {
      await tester.pumpWidget(
        _app(
          ApplianceThemeData.light(),
          ApplianceIconButton(
            icon: const Icon(LucideIcons.bold),
            semanticLabel: 'Bold',
            selected: true,
            style: style,
            onPressed: _tap,
          ),
        ),
      );
      await tester.pumpAndSettle();
      return tester.getCenter(find.byType(ApplianceLamp));
    }

    expect(
      await lamp(_full),
      await lamp(ApplianceIconButton.styleFrom(shape: const CircleBorder())),
    );
  });
}

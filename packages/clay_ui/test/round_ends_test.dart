// The corner scale's fullMaxRadius is the most a round end of a control reaches:
// an icon button, a chip, a search field, a button shaped as a pill. A switch, a
// slider, a progress bar, a radio button and a person's picture stay round.
import 'package:clay_ui/clay_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ui_core/ui_core.dart' show RawCorner, RawCorners;
import 'package:ui_core_test/round_ends.dart';

ClayThemeData _theme(double? most) {
  final own = ClayThemeData.light();
  return own.copyWith(
    shapeScheme: own.shapeScheme.copyWith(
      corners: own.shapeScheme.corners.copyWith(fullMaxRadius: most),
    ),
  );
}

void _tap() {}

void _ignore(Object? _) {}

void main() {
  testRoundEnds(
    app: (most, home) => ClayApp(theme: _theme(most), home: home),
    ends: {
      'a button shaped as a pill': () => ClayButton(
        onPressed: _tap,
        style: ClayButton.styleFrom(
          corners: const RawCorners.all(RawCorner.full),
        ),
        child: const Text('Save'),
      ),
      'an icon button': () => const ClayIconButton(
        onPressed: _tap,
        icon: Icon(LucideIcons.heart),
        tooltip: 'Save',
      ),
      'a chip': () => const ClayChip(
        label: Text('Quick'),
        selected: true,
        onSelected: _ignore,
      ),
      'a tag': () => const ClayTag(Text('Quick')),
      'a count': () =>
          const ClayBadge(count: 12, child: SizedBox.square(dimension: 32)),
      'tabs': () => const ClayTabBar(
        tabs: [Text('Method'), Text('Ingredients')],
        selectedIndex: 0,
        onTap: _ignore,
      ),
      'page keys': () =>
          const ClayPagination(page: 1, pageCount: 4, onPageChanged: _ignore),
      'a search field': () => const ClaySearchField(hintText: 'Search'),
      'a slide to confirm': () =>
          const ClaySlideToConfirm(label: 'Slide to pay', onConfirm: _tap),
    },
    always: {
      'a switch': () => const ClaySwitch(
        value: true,
        onChanged: _ignore,
        semanticLabel: 'Alerts',
      ),
      'a slider': () => const ClaySlider(
        value: .5,
        onChanged: _ignore,
        semanticLabel: 'Volume',
      ),
      'a progress bar': () =>
          const ClayProgressBar(value: .5, semanticLabel: 'Upload'),
      "a person's picture": () => const ClayAvatar(name: 'Noa Ferreira'),
    },
  );

  testWidgets('an icon tile goes along with the round ends', (tester) async {
    for (final (most, radius) in [(null, 14.4), (24.0, 14.4), (12.0, 7.2)]) {
      await tester.pumpWidget(
        ClayApp(
          theme: _theme(most),
          home: const Center(
            child: ClayIconTile(size: 40, child: Icon(LucideIcons.heart)),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final face = tester.widget<ClaySurface>(find.byType(ClaySurface));
      expect(face.decoration.radius, moreOrLessEquals(radius, epsilon: .01));
    }
  });
}

// The corner scale's fullMaxRadius is the most a round end of a control reaches:
// a button, a chip, a search field. A switch, a slider, a
// progress bar and a person's picture stay round.
import 'package:gloss_ui/gloss_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ui_core_test/round_ends.dart';

GlossThemeData _theme(double? most) {
  final own = GlossThemeData.light();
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
    app: (most, home) =>
        GlossApp(theme: _theme(most), brightness: Brightness.light, home: home),
    ends: {
      'a button': () => const GlossButton(onPressed: _tap, child: Text('Save')),
      'an icon button': () => const GlossIconButton(
        onPressed: _tap,
        icon: Icon(LucideIcons.heart),
        tooltip: 'Save',
      ),
      'a chip': () => const GlossChip(
        label: Text('Quick'),
        selected: true,
        onSelected: _ignore,
      ),
      'a tag': () => const GlossTag(Text('Quick')),
      'a count': () =>
          const GlossBadge(count: 12, child: SizedBox.square(dimension: 32)),
      'a segmented control': () => const GlossSegmentedButton<int>(
        selected: 1,
        onChanged: _ignore,
        segments: [
          GlossSegment(value: 0, label: Text('Week')),
          GlossSegment(value: 1, label: Text('Month')),
          GlossSegment(value: 2, label: Text('Year')),
        ],
      ),
      'tabs': () => const GlossTabBar(
        tabs: [Text('Method'), Text('Ingredients')],
        selectedIndex: 0,
        onTap: _ignore,
      ),
      'a split button': () => const GlossSplitButton(
        label: Text('Plan'),
        onPressed: _tap,
        actions: [GlossSplitAction(label: 'Friday', onPressed: _tap)],
      ),
      'a search field': () => const GlossSearchField(hintText: 'Search'),
      'the key of a disclosure': () => GlossDisclosure(
        title: const Text('Shipping'),
        // The slab it stands on has a step of the scale.
        style: GlossDisclosure.styleFrom(borderRadius: BorderRadius.zero),
        child: const Text('Two days'),
      ),
      'a skeleton': () => const GlossSkeleton(width: 120, height: 40),
      'a slide to confirm': () =>
          const GlossSlideToConfirm(label: 'Slide to pay', onConfirm: _tap),
      'a hold to confirm': () =>
          const GlossHoldToConfirm(label: 'Hold to delete', onConfirm: _tap),
    },
    always: {
      'a switch': () => const GlossSwitch(
        value: true,
        onChanged: _ignore,
        semanticLabel: 'Alerts',
      ),
      'a slider': () => const GlossSlider(
        value: .5,
        onChanged: _ignore,
        semanticLabel: 'Volume',
      ),
      'a progress bar': () => const GlossProgressBar(
        value: .5,
        height: 14,
        semanticLabel: 'Upload',
      ),
      "a person's picture": () => const GlossAvatar(name: 'Noa Ferreira'),
    },
  );
}

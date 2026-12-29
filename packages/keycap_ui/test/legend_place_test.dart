// A theme prints the words of its keys in the middle or in a corner (KeycapThemeData.legend): all its keys in the same
// place, and a key no higher for it.
import 'package:flutter_test/flutter_test.dart';
import 'package:keycap_ui/keycap_parts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

KeycapThemeData _theme(KeycapLegendPlacement legend) => KeycapThemeData(
  colors: KeycapColors.light,
  density: const RawDensity(vertical: 1),
  profile: KeycapProfile.sa,
  legend: legend,
);

Future<void> _open(
  WidgetTester tester,
  KeycapThemeData theme,
  Widget child,
) async {
  tester.view.physicalSize = const Size(700, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    KeycapApp(
      theme: theme,
      darkTheme: theme,
      home: KeycapScreen(body: child),
    ),
  );
  await tester.pumpAndSettle();
}

/// Every kind of key with a row of words, each saying what it is.
final _keys = SizedBox(
  width: 500,
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 12,
    children: [
      KeycapButton(onPressed: () {}, child: const Text('Alpha')),
      KeycapButton.modifier(onPressed: () {}, child: const Text('Modifier')),
      KeycapButton.accent(
        onPressed: () {},
        icon: const Icon(LucideIcons.send),
        child: const Text('Accent'),
      ),
      KeycapSegmentedButton<int>(
        segments: const [
          KeycapSegment(value: 0, label: Text('Chosen')),
          KeycapSegment(value: 1, label: Text('Segment')),
        ],
        selected: const {0},
        onSelectionChanged: (_) {},
      ),
      KeycapTabBar<int>(
        tabs: const [
          KeycapSegment(value: 0, label: Text('Open')),
          KeycapSegment(value: 1, label: Text('Tab')),
        ],
        value: 0,
        onChanged: (_) {},
      ),
      KeycapToggleGroup<int>(
        options: const [KeycapToggleOption(value: 0, label: Text('Toggle'))],
        selected: const {},
        onSelectionChanged: (_) {},
      ),
      KeycapSplitButton(
        label: const Text('Split'),
        onPressed: () {},
        actions: [RawSplitAction(label: 'Later', onPressed: () {})],
      ),
      KeycapSelect<int>(
        semanticLabel: 'Kind',
        items: const [KeycapSelectItem(value: 0, label: Text('Select'))],
        value: 0,
        onChanged: (_) {},
      ),
      KeycapDatePicker(
        semanticLabel: 'Day',
        hintText: 'Date',
        value: null,
        firstDate: DateTime(2026),
        lastDate: DateTime(2027),
        onChanged: (_) {},
      ),
      KeycapHoldToConfirm(label: 'Hold', onConfirm: () {}),
    ],
  ),
);

const _names = [
  'Alpha',
  'Modifier',
  'Accent',
  'Segment',
  'Tab',
  'Toggle',
  'Split',
  'Select',
  'Date',
  'Hold',
];

void main() {
  setUpAll(keycapLoadFonts);

  Rect capOf(WidgetTester tester, String words) => tester.getRect(
    find
        .ancestor(
          of: find.text(words).last,
          matching: find.byType(AnimatedKeycapCap),
        )
        .first,
  );

  testWidgets('words in the corner are there on every key', (tester) async {
    for (final direction in TextDirection.values) {
      await _open(
        tester,
        _theme(KeycapLegendPlacement.topStart),
        Directionality(textDirection: direction, child: _keys),
      );
      for (final name in _names) {
        final cap = capOf(tester, name);
        final words = tester.getRect(find.text(name).last);
        // The back wall is 4 or so, the words begin 3 or 4 under it.
        expect(
          words.top - cap.top,
          inInclusiveRange(3, 12),
          reason: '$name stands at the top',
        );
        expect(
          words.center.dy,
          lessThan(cap.center.dy - 4),
          reason: '$name stands over the middle',
        );
        final start = direction == TextDirection.ltr
            ? words.left - cap.left
            : cap.right - words.right;
        // Accent has its sign before the words.
        expect(
          start - (name == 'Accent' ? 26 : 0),
          inInclusiveRange(10, 22),
          reason: '$name begins at the reading start, $direction',
        );
      }
    }
  });

  testWidgets('a key in a bar is as high as those with a sign', (tester) async {
    for (final legend in KeycapLegendPlacement.values) {
      final theme = _theme(legend);
      await _open(
        tester,
        theme,
        SizedBox(
          height: 60,
          child: Row(
            children: [
              KeycapButton(onPressed: () {}, child: const Text('New')),
              KeycapIconButton(
                icon: const Icon(LucideIcons.search),
                semanticLabel: 'Search',
                onPressed: () {},
              ),
            ],
          ),
        ),
      );
      final word = capOf(tester, 'New');
      final sign = tester.getRect(find.byType(AnimatedKeycapCap).last);
      expect(word.height, theme.controlHeight, reason: legend.name);
      expect(word.top, sign.top, reason: legend.name);
      expect(word.bottom, sign.bottom, reason: legend.name);
    }
  });
}

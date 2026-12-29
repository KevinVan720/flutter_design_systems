// A rail and a drawer used on their own keep what they hold clear of a phone's
// notch and home bar; their ground runs to the screen's edges.
import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_ui/minimal_ui.dart';

const _notch = 59.0, _home = 21.0;

const _places = [
  MinimalNavItem(Icon(IconData(0x41)), 'Inbox'),
  MinimalNavItem(Icon(IconData(0x42)), 'Projects'),
];

Widget _head() => const SizedBox(key: ValueKey('head'), width: 20, height: 20);

Widget _foot() => const SizedBox(key: ValueKey('foot'), width: 20, height: 20);

final _columns = <String, (Type, Widget Function())>{
  'rail': (
    MinimalNavigationRail,
    () => MinimalNavigationRail(
      destinations: _places,
      selectedIndex: 0,
      onDestinationSelected: (_) {},
      leading: _head(),
      trailing: _foot(),
    ),
  ),
  'drawer': (
    MinimalNavigationDrawer,
    () => MinimalNavigationDrawer(
      sections: const [MinimalNavigationSection(destinations: _places)],
      selectedIndex: 0,
      onDestinationSelected: (_) {},
      header: _head(),
      footer: _foot(),
    ),
  ),
};

/// The column at the start of an 844 by 390 screen: a phone on its side.
Future<void> _app(
  WidgetTester tester,
  Widget column, {
  EdgeInsets screen = EdgeInsets.zero,
  TextDirection direction = TextDirection.ltr,
  bool safeArea = false,
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = const Size(844, 390);
  addTearDown(tester.view.reset);
  final row = Row(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      column,
      const Expanded(child: SizedBox()),
    ],
  );
  await tester.pumpWidget(
    MinimalApp(
      home: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(padding: screen, viewPadding: screen),
          child: Directionality(
            textDirection: direction,
            child: safeArea ? SafeArea(child: row) : row,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  for (final MapEntry(key: name, value: (type, column)) in _columns.entries) {
    for (final direction in TextDirection.values) {
      testWidgets('$name keeps clear of the screen (${direction.name})', (
        tester,
      ) async {
        final rtl = direction == TextDirection.rtl;
        await _app(tester, column(), direction: direction);
        final plain = tester.getRect(find.byType(type));
        final head = tester.getRect(find.byKey(const ValueKey('head')));
        final foot = tester.getRect(find.byKey(const ValueKey('foot')));

        await _app(
          tester,
          column(),
          direction: direction,
          screen: const EdgeInsets.fromLTRB(_notch, 24, _notch, _home),
        );
        // Its ground stays on the screen's edges, as much wider as the notch.
        final box = tester.getRect(find.byType(type));
        expect(box.top, 0);
        expect(box.bottom, 390);
        expect(rtl ? box.right : box.left, rtl ? 844 : 0);
        expect(box.width, plain.width + _notch);
        // What it holds moves in.
        final aside = Offset(rtl ? -_notch : _notch, 0);
        expect(
          tester.getRect(find.byKey(const ValueKey('head'))),
          head.shift(aside + const Offset(0, 24)),
        );
        expect(
          tester.getRect(find.byKey(const ValueKey('foot'))),
          foot.shift(aside - const Offset(0, _home)),
        );
      });
    }

    testWidgets('$name in a safe area adds nothing', (tester) async {
      await _app(tester, column());
      final plain = tester.getSize(find.byType(type));
      await _app(
        tester,
        column(),
        safeArea: true,
        screen: const EdgeInsets.fromLTRB(_notch, 24, 0, _home),
      );
      expect(
        tester.getRect(find.byType(type)),
        const Offset(_notch, 24) & Size(plain.width, 390 - 24 - _home),
      );
      expect(
        tester.getRect(find.byKey(const ValueKey('foot'))).bottom,
        lessThanOrEqualTo(390 - _home),
      );
    });
  }
}

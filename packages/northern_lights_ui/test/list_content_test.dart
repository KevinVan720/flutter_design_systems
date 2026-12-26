import 'package:flutter_test/flutter_test.dart';
import 'package:northern_lights_ui/northern_lights_ui.dart';

final Set<int> _built = {};

Widget _row(int index) => Builder(
  builder: (context) {
    _built.add(index);
    return SizedBox(height: 48, child: Text('Row $index'));
  },
);

ListView _list({bool shrinkWrap = false}) => ListView.builder(
  padding: EdgeInsets.zero,
  shrinkWrap: shrinkWrap,
  itemCount: 30,
  itemBuilder: (context, index) => _row(index),
);

/// What an app may put on a dialog, a sheet or a popover. The second value
/// says whether only the rows in sight are built.
final Map<String, (Widget Function(), bool)> _contents = {
  'a list': (_list, true),
  'a list of a fixed width': (() => SizedBox(width: 240, child: _list()), true),
  'a list group': (
    () => AuroraListGroup(children: [for (var i = 0; i < 30; i++) _row(i)]),
    false,
  ),
  'a head over an expanded list': (
    () => Column(
      children: [
        const Text('Head'),
        Expanded(child: _list()),
      ],
    ),
    true,
  ),
  'a head over a flexible list': (
    () => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text('Head'),
        Flexible(child: _list(shrinkWrap: true)),
      ],
    ),
    true,
  ),
  'a list as tall as its rows': (() => _list(shrinkWrap: true), true),
};

void main() {
  final places = <String, void Function(BuildContext, Widget Function())>{
    'dialog': (context, content) => showAuroraDialog<void>(
      context: context,
      builder: (context) =>
          AuroraDialog(title: const Text('Title'), content: content()),
    ),
    'bottom sheet': (context, content) => showAuroraBottomSheet<void>(
      context: context,
      title: const Text('Title'),
      builder: (context) => content(),
    ),
    'side sheet': (context, content) => showAuroraSideSheet<void>(
      context: context,
      title: const Text('Title'),
      builder: (context) => content(),
    ),
  };

  for (final keyboard in [false, true]) {
    for (final MapEntry(key: name, value: (content, lazy))
        in _contents.entries) {
      Future<void> check(WidgetTester tester, Widget button) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(402, 874);
        if (keyboard) {
          tester.view.viewInsets = const FakeViewPadding(bottom: 336);
        }
        addTearDown(tester.view.reset);
        await tester.pumpWidget(AuroraApp(home: Center(child: button)));
        await tester.tap(find.text('Open'));
        _built.clear();
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('Row 0'), findsOneWidget);
        expect(_built, lazy ? hasLength(lessThan(30)) : hasLength(30));

        // The rows stand over the keyboard, and the last one can be reached.
        final bottom = keyboard ? 874.0 - 336 : 874.0;
        for (var i = 0; i < 14; i++) {
          final seen = find.textContaining('Row ').hitTestable();
          expect(seen, findsWidgets);
          await tester.drag(seen.last, const Offset(0, -160));
          await tester.pump(const Duration(milliseconds: 100));
        }
        await tester.pumpAndSettle();
        expect(find.text('Row 29').hitTestable(), findsOneWidget);
        expect(
          tester.getRect(find.text('Row 29')).bottom,
          lessThanOrEqualTo(bottom),
        );
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
      }

      final when = keyboard ? ' over the keyboard' : '';
      for (final MapEntry(key: place, value: open) in places.entries) {
        testWidgets('a $place holds $name$when', (tester) async {
          await check(
            tester,
            Builder(
              builder: (context) => AuroraButton(
                onPressed: () => open(context, content),
                child: const Text('Open'),
              ),
            ),
          );
        });
      }
      testWidgets('a popover holds $name$when', (tester) async {
        await check(
          tester,
          AuroraPopover(
            builder: (context, anchor) => AuroraButton(
              onPressed: anchor.toggle,
              child: const Text('Open'),
            ),
            content: (context, close) => content(),
          ),
        );
      });
    }
  }
}

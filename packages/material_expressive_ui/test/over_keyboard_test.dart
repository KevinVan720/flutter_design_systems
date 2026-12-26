// A dialog, a sheet, a side sheet and a popover as the on-screen keyboard
// comes up: what is typed shows, and the rest is a scroll away.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_expressive_ui/material_expressive_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';

// A phone, its keyboard, its notch and bars and its text size; the same with
// text twice as large; a small one; and two on their side.
const _windows = [
  (Size(402, 874), 336.0, FakeViewPadding(top: 62, bottom: 34), 1.0),
  (Size(402, 874), 336.0, FakeViewPadding(top: 62, bottom: 34), 2.0),
  (Size(320, 568), 260.0, FakeViewPadding(top: 20), 1.0),
  (
    Size(844, 390),
    200.0,
    FakeViewPadding(left: 47, right: 47, bottom: 21),
    1.0,
  ),
  (Size(800, 360), 200.0, FakeViewPadding(top: 24), 1.0),
];

const _open = ValueKey('open');

Widget _app(Widget home) =>
    ExpressiveApp(debugShowCheckedModeBanner: false, home: home);

Widget _field(String label) => ExpressiveTextField(labelText: label);

Widget _button(String label, VoidCallback onPressed) =>
    ExpressiveFilledButton(onPressed: onPressed, child: Text(label));

Widget _opener(VoidCallback onPressed) =>
    KeyedSubtree(key: _open, child: _button('Open', onPressed));

List<Widget> _actions() => [_button('Cancel', () {}), _button('Save', () {})];

Widget _fields() => Column(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.stretch,
  spacing: 12,
  children: [_field('Name'), _field('Note')],
);

Widget _oneField() => Column(
  mainAxisSize: MainAxisSize.min,
  spacing: 12,
  children: [_field('Name'), _button('Save', () {})],
);

Widget _opens(void Function(BuildContext context) show) =>
    Builder(builder: (context) => _opener(() => show(context)));

// Each with how far down the page its button stands.
final _parts = <String, (double, Widget Function(Widget content))>{
  'a dialog': (
    0.3,
    (content) => _opens(
      (context) => showExpressiveDialog<void>(
        context: context,
        builder: (context) => ExpressiveDialog(
          title: const Text('Rename'),
          content: content,
          actions: [
            ExpressiveDialogAction(const Text('Cancel'), onPressed: () {}),
            ExpressiveDialogAction(const Text('Save'), onPressed: () {}),
          ],
        ),
      ),
    ),
  ),
  'a sheet': (
    0.3,
    (content) => _opens(
      (context) => showExpressiveBottomSheet<void>(
        context,
        builder: (context) => SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Rename'),
              content,
              Wrap(spacing: 8, runSpacing: 8, children: _actions()),
            ],
          ),
        ),
      ),
    ),
  ),
  'a side sheet': (
    0.3,
    (content) => _opens(
      (context) => ExpressiveSheet.show<void>(
        context,
        title: 'Rename',
        actions: _actions(),
        builder: (context) => content,
      ),
    ),
  ),
  'a popover': (0.3, _popover),
  'a popover from low on the page': (0.65, _popover),
};

Widget _popover(Widget content) => ExpressivePopover(
  label: 'More',
  content: (context) => SizedBox(width: 280, child: content),
  builder: (context, m) => _opener(m.toggle),
);

// Opens a part holding [content].
Future<void> _show(WidgetTester tester, String name, Widget content) async {
  final (down, part) = _parts[name]!;
  await tester.pumpWidget(
    _app(
      Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: EdgeInsets.only(top: tester.view.physicalSize.height * down),
          child: part(content),
        ),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 500));
  await tester.tap(find.byKey(_open));
}

// Whether each limits the height of what it holds, so that a list in it
// scrolls itself; the others scroll all they hold.
const _lists = {
  'a dialog': false,
  'a sheet': false,
  'a side sheet': false,
  'a popover': false,
};

void main() {
  for (final (size, keyboard, bars, text) in _windows) {
    final window =
        '${size.width.toInt()} by ${size.height.toInt()}, text at $text';
    for (final name in _parts.keys) {
      testWidgets('$name over the keyboard, $window', (tester) async {
        tester.view
          ..devicePixelRatio = 1
          ..physicalSize = size
          ..padding = bars
          ..viewPadding = bars;
        tester.platformDispatcher.textScaleFactorTestValue = text;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await _show(
          tester,
          name,
          name.startsWith('a popover') ? _oneField() : _fields(),
        );
        for (var i = 0; i < 20; i++) {
          await tester.pump(const Duration(milliseconds: 50));
        }
        expect(
          await tester.runDesignCheck(DesignKeyboardCheck(height: keyboard)),
          hasNoDesignProblems,
        );
      });
    }
  }

  // What an app puts in them is often a list.
  for (final size in const [Size(402, 874), Size(1280, 900)]) {
    for (final MapEntry(key: name, value: limitsHeight) in _lists.entries) {
      testWidgets('$name holds a list, ${size.width.toInt()} wide', (
        tester,
      ) async {
        tester.view
          ..devicePixelRatio = 1
          ..physicalSize = size;
        addTearDown(tester.view.reset);
        final check = DesignListContentCheck(
          limitsHeight: limitsHeight,
          group: (rows) => ExpressiveListSection(children: rows),
          open: (content) async {
            await _show(
              tester,
              name,
              // Laid out to its content's own width, which a list has none of.
              name == 'a dialog'
                  ? SizedBox(width: 240, child: content)
                  : content,
            );
            if (name != 'a sheet') return;
            // It opens half way when what it holds is tall: a drag up brings
            // all of it up.
            for (var i = 0; i < 20; i++) {
              await tester.pump(const Duration(milliseconds: 50));
            }
            await tester.dragFrom(
              tester.getCenter(find.byType(ExpressiveSheetDragHandle)),
              const Offset(0, -500),
            );
          },
        );
        expect(await check.check(tester), hasNoDesignProblems);
      });
    }
  }
}

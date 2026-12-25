// A dialog, a sheet, a side sheet, a popover and the command palette as the
// on-screen keyboard comes up: what is typed shows, and the rest is a scroll
// away.
import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_ui.dart';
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
    LacquerApp(debugShowCheckedModeBanner: false, home: home);

Widget _field(String label) => LacquerTextField(labelText: label);

Widget _button(String label, VoidCallback onPressed) =>
    LacquerButton(onPressed: onPressed, child: Text(label));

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
      (context) => showLacquerDialog<void>(
        context: context,
        builder: (context) => LacquerDialog(
          title: const Text('Rename'),
          content: content,
          actions: _actions(),
        ),
      ),
    ),
  ),
  'a sheet': (
    0.3,
    (content) => _opens(
      (context) => showLacquerBottomSheet<void>(
        context: context,
        title: const Text('Rename'),
        footer: _actions(),
        builder: (context) => content,
      ),
    ),
  ),
  'a side sheet': (
    0.3,
    (content) => _opens(
      (context) => showLacquerSideSheet<void>(
        context: context,
        title: const Text('Rename'),
        footer: _actions(),
        builder: (context) => content,
      ),
    ),
  ),
  'a popover': (0.3, _popover),
  'a popover from low on the page': (0.65, _popover),
  'the command palette': (
    0.3,
    (content) => _opens(
      (context) => showLacquerCommandPalette(
        context,
        commands: [
          for (var i = 0; i < 12; i++)
            LacquerCommand(label: Text('Command $i'), onPressed: () {}),
        ],
      ),
    ),
  ),
};

Widget _popover(Widget content) => LacquerPopover(
  semanticLabel: 'More',
  builder: (context, toggle, isOpen) => _opener(toggle),
  content: (context, close) => content,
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
  'a dialog': true,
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
          group: (rows) => LacquerListGroup(children: rows),
          open: (content) => _show(tester, name, content),
        );
        expect(await check.check(tester), hasNoDesignProblems);
      });
    }
  }

  testWidgets('a finger on the list reaches the last command', (tester) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(320, 568)
      ..viewInsets = const FakeViewPadding(bottom: 260);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      _app(_parts['the command palette']!.$2(const SizedBox())),
    );
    await tester.tap(find.byKey(_open));
    await tester.pumpAndSettle();
    await tester.drag(find.text('Command 1'), const Offset(0, -2000));
    await tester.pumpAndSettle();
    final last = tester.getRect(find.text('Command 11'));
    expect(last.bottom, lessThan(568 - 260));
    expect(find.text('Command 11').hitTestable(), findsOneWidget);
  });
}

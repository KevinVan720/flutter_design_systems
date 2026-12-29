/// Tests a design system runs on what opens over a page: an open dialog, sheet
/// or menu follows the app's theme when it changes, as a page does.
///
/// ```dart
/// testPanelTheme(
///   app: (brightness, home) => PlannerApp(brightness: brightness, home: home),
///   theme: (brightness, child) =>
///       PlannerTheme(brightness: brightness, child: child),
///   card: (child) => PlannerCard(child: child),
///   panels: {
///     'a sheet': (context, words) => showPlannerSheet<void>(
///       context: context,
///       title: const Text('New task'),
///       builder: (context) => Text(words),
///     ),
///   },
///   controls: {
///     'a select': (words) =>
///         PlannerSelect(options: ['Rename', words], onChanged: (_) {}),
///   },
/// );
/// ```
library;

import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Tests that what the design system opens over a page wears the theme that is
/// in force there, by what it draws.
///
/// [app] makes the design system's app in light or dark mode with a home, and
/// [theme] puts a theme of its own round a part of the page. [card] is a part of
/// the design system with others in it; the panels are opened from in there, as
/// an app's mostly are. [panels] open a
/// dialog, a sheet or a menu each from a context on the page, with the words it
/// is given in it; [controls] make a control each whose list or menu has an
/// entry of these words, and a tap in the middle of the control opens it.
///
/// Opened in light mode, a panel looks as one opened in dark mode once the app
/// has turned dark, and so does the page behind it. One opened from a part of the page with a theme of its own
/// wears that, and keeps it whatever the app does. Flutter's
/// `InheritedTheme.capture` gives a route just that; a copy of the theme, read
/// as the panel opens, leaves it in the colours of that moment.
void testPanelTheme({
  required Widget Function(Brightness brightness, Widget home) app,
  required Widget Function(Brightness brightness, Widget child) theme,
  Widget Function(Widget child)? card,
  Map<String, void Function(BuildContext context, String words)> panels =
      const {},
  Map<String, Widget Function(String words)> controls = const {},
}) {
  assert(panels.isNotEmpty || controls.isNotEmpty, 'nothing opens');

  void test(
    String name,
    Widget page,
    Future<void> Function(WidgetTester tester) open,
  ) => testWidgets('$name follows the app\'s theme', (tester) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = _size;
    addTearDown(tester.view.reset);

    Future<void> show(Brightness mode, {Brightness? own}) async {
      final part = _Page(child: page);
      final held = Center(
        child: SizedBox(
          width: 360,
          height: 480,
          child: card?.call(part) ?? part,
        ),
      );
      await tester.pumpWidget(
        RepaintBoundary(
          key: _window,
          child: app(mode, own == null ? held : theme(own, held)),
        ),
      );
      await _wait(tester);
    }

    Future<void> close() async {
      await tester.pumpWidget(const SizedBox());
      await _wait(tester);
    }

    Future<_Picture> opened(Brightness mode, {Brightness? own}) async {
      await show(mode, own: own);
      await open(tester);
      await _wait(tester);
      return _picture(tester);
    }

    final light = await opened(Brightness.light);
    await close();
    final dark = await opened(Brightness.dark);
    await close();
    final apart = light.from(dark);
    expect(
      apart,
      greaterThan(4),
      reason: 'It looks the same in light and in dark mode.',
    );

    // Closer to [wanted] than to the other by far. Glass lets a little of the
    // page behind it through.
    void looks(_Picture now, _Picture wanted, String reason) =>
        expect(now.from(wanted) / apart, lessThan(.3), reason: reason);

    await opened(Brightness.light);
    await show(Brightness.dark);
    final turned = await _picture(tester);
    looks(
      turned,
      dark,
      'The app turned dark, and it kept the theme it was opened in.',
    );
    // What veils the page behind it may be a little lighter or darker than the
    // other mode's.
    final behind = light.behind(dark);
    if (behind > 4) {
      expect(
        turned.behind(dark) / behind,
        lessThan(.4),
        reason:
            'The app turned dark, and the page behind it is veiled in the '
            'colour it was opened in.',
      );
    }
    await close();

    looks(
      await opened(Brightness.light, own: Brightness.dark),
      dark,
      'It does not wear the theme round what opened it.',
    );
    await close();

    await opened(Brightness.light, own: Brightness.light);
    await show(Brightness.dark, own: Brightness.light);
    looks(
      await _picture(tester),
      light,
      'The app turned dark, and it lost the theme round what opened it.',
    );
    await close();
  });

  for (final MapEntry(key: name, value: open) in panels.entries) {
    test(
      name,
      const Align(child: SizedBox(key: _page, width: 120, height: 48)),
      (tester) async {
        open(tester.element(find.byKey(_page)), _words);
      },
    );
  }
  for (final MapEntry(key: name, value: control) in controls.entries) {
    test(
      name,
      Center(
        child: KeyedSubtree(key: _page, child: control(_words)),
      ),
      (tester) => tester.tap(find.byKey(_page)),
    );
  }
}

// A page has text and icons of its own, in the colours of the theme round it.
class _Page extends StatelessWidget {
  const _Page({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => DefaultTextStyle(
    style: DefaultTextStyle.of(context).style,
    child: IconTheme(data: IconTheme.of(context), child: child),
  );
}

// Long enough for a theme to change and a panel to open; some designs never
// stand still.
Future<void> _wait(WidgetTester tester) async {
  for (var i = 0; i < 16; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

// What is drawn round the words on the panel: its ground and their ink.
Future<_Picture> _picture(WidgetTester tester) async {
  final words = find.byElementPredicate(
    (element) =>
        element.widget is RichText &&
        (element.widget as RichText).text.toPlainText().toLowerCase().contains(
          _words.toLowerCase(),
        ),
  );
  expect(words, findsWidgets, reason: 'It does not show "$_words".');
  final place = tester
      .getRect(words.last)
      .inflate(4)
      .intersect(Offset.zero & _size);
  expect(place.isEmpty, isFalse, reason: 'It shows "$_words" out of sight.');
  return (await tester.runAsync(() async {
    final image = await tester
        .renderObject<RenderRepaintBoundary>(find.byKey(_window))
        .toImage();
    final bytes = (await image.toByteData(
      format: ui.ImageByteFormat.rawStraightRgba,
    ))!;
    final width = image.width;
    image.dispose();
    List<int> within(Rect place) => [
      for (var y = place.top.ceil(); y < place.bottom.floor(); y++)
        for (var x = place.left.ceil(); x < place.right.floor(); x++)
          for (var part = 0; part < 3; part++)
            bytes.getUint8((y * width + x) * 4 + part),
    ];
    return _Picture(within(place), within(_edge));
  }))!;
}

class _Picture {
  const _Picture(this._panel, this._page);

  // Red, green and blue of every pixel round the words.
  final List<int> _panel;

  // The same at the window's edge, where most panels leave the page to see.
  final List<int> _page;

  // How far the two are apart, a pixel and colour on average: 0 to 255.
  double from(_Picture other) => _apart(_panel, other._panel);

  double behind(_Picture other) => _apart(_page, other._page);

  static double _apart(List<int> one, List<int> other) {
    expect(one.length, other.length, reason: 'It has another size.');
    var apart = 0;
    for (var i = 0; i < one.length; i++) {
      apart += (one[i] - other[i]).abs();
    }
    return apart / one.length;
  }
}

const _words = 'Archive';
const _window = ValueKey<String>('ui_core_test window');
const _page = ValueKey<String>('ui_core_test page');
const _size = Size(402, 874);
const _edge = Rect.fromLTWH(0, 120, 12, 120);

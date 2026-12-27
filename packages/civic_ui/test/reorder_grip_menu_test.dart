// A reorderable list's row is its words and a grip at its end, nothing more:
// a drag on the grip moves it, a press on the grip (or Enter or Space) opens
// a small menu, "Move up" and "Move down", for whoever can't drag. The row
// moved keeps the focus on its grip. At every width, in German and Arabic and
// with large text, nothing overflows.
import 'package:civic_ui/civic_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/ui_core_test.dart';

/// Shows [part] on a page [width] wide, in [locale], its words at [text] times their size.
Future<void> _show(
  WidgetTester tester,
  Widget part, {
  double width = 390,
  double text = 1,
  Locale locale = const Locale('en'),
}) async {
  tester.view
    ..physicalSize = Size(width, 1600)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  tester.platformDispatcher.textScaleFactorTestValue = text;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await tester.pumpWidget(
    CivicApp(
      locale: locale,
      supportedLocales: const [Locale('en'), Locale('ar'), Locale('de')],
      home: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: part,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// A list that keeps its [order].
class _Documents extends StatefulWidget {
  const _Documents(this.order, {super.key});
  final List<String> order;

  @override
  State<_Documents> createState() => _DocumentsState();
}

class _DocumentsState extends State<_Documents> {
  @override
  Widget build(BuildContext context) => CivicReorderableList<String>(
    items: widget.order,
    labelOf: (d) => d,
    onReorder: (from, to) =>
        setState(() => widget.order.insert(to, widget.order.removeAt(from))),
  );
}

/// The grip of [row]: the last thing named after it.
Finder _grip(String row) => find.bySemanticsLabel(row).last;

/// Whether the focus is on [row]'s grip.
bool _onGrip(WidgetTester tester, String row) =>
    isSemantics(isFocused: true).matches(tester.getSemantics(_grip(row)), {});

void main() {
  List<String> three() => ['Proof of address', 'Vehicle logbook', 'Photo ID'];

  testWidgets('a row holds its words and one grip, 48 by 48, at its end', (
    tester,
  ) async {
    await _show(tester, _Documents(three()));
    final list = tester.getRect(find.byType(CivicReorderableList<String>));
    expect(find.byType(CivicLink), findsNothing);
    expect(find.text('Move up'), findsNothing);
    for (final row in three()) {
      final words = tester.getRect(find.text(row));
      final grip = tester.getRect(_grip(row));
      expect(words.left - list.left, 16, reason: row);
      expect(list.right - grip.right, 0, reason: row);
      expect(grip.size, const Size(48, 48), reason: row);
      expect(grip.center.dy, closeTo(words.center.dy, .5), reason: row);
    }
  });

  testWidgets('a press on the grip opens the menu, a choice moves the row', (
    tester,
  ) async {
    final order = three();
    await _show(tester, _Documents(order));
    for (final kind in [PointerDeviceKind.touch, PointerDeviceKind.mouse]) {
      await tester.tap(_grip('Proof of address'), kind: kind);
      await tester.pumpAndSettle();
      expect(find.text('Move up'), findsOneWidget, reason: '$kind');
      await tester.tap(find.text('Move down'), kind: kind);
      await tester.pumpAndSettle();
      expect(find.text('Move down'), findsNothing, reason: '$kind');
    }
    expect(order, ['Vehicle logbook', 'Photo ID', 'Proof of address']);
  });

  testWidgets('a drag on the grip moves the row and opens no menu', (
    tester,
  ) async {
    for (final kind in [PointerDeviceKind.touch, PointerDeviceKind.mouse]) {
      final order = three();
      await _show(tester, _Documents(order, key: UniqueKey()));
      final from = tester.getCenter(_grip('Proof of address'));
      final to = tester.getCenter(_grip('Vehicle logbook'));
      final hand = await tester.startGesture(from, kind: kind);
      await tester.pump(const Duration(milliseconds: 20));
      for (var step = 1; step <= 10; step++) {
        await hand.moveTo(
          Offset.lerp(from, to + const Offset(0, 12), step / 10)!,
        );
        await tester.pump(const Duration(milliseconds: 16));
      }
      await hand.up();
      await tester.pumpAndSettle();
      expect(order.indexOf('Proof of address'), 1, reason: '$kind');
      expect(find.text('Move up'), findsNothing, reason: '$kind');
    }
  });

  for (final key in [LogicalKeyboardKey.enter, LogicalKeyboardKey.space]) {
    testWidgets('${key.keyLabel} opens the menu, and the row keeps the focus', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final order = three();
      await _show(tester, _Documents(order));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(_onGrip(tester, 'Proof of address'), isTrue);
      for (var place = 1; place <= 2; place++) {
        await tester.sendKeyEvent(key);
        await tester.pumpAndSettle();
        expect(find.text('Move down'), findsOneWidget);
        // The first row can't go up: its menu starts on "Move down".
        if (place > 1) {
          await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
          await tester.pumpAndSettle();
        }
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();
        expect(order.indexOf('Proof of address'), place);
        expect(_onGrip(tester, 'Proof of address'), isTrue, reason: '$place');
      }
      // Alt with an arrow still moves it at once.
      await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
      await tester.pumpAndSettle();
      expect(order.indexOf('Proof of address'), 1);
      // Escape closes the menu and changes nothing.
      await tester.sendKeyEvent(key);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('Move down'), findsNothing);
      expect(order.indexOf('Proof of address'), 1);
      expect(_onGrip(tester, 'Proof of address'), isTrue);
      semantics.dispose();
    });
  }

  testWidgets('the menu takes the words an app gives it', (tester) async {
    await _show(
      tester,
      CivicReorderableList<String>(
        items: three(),
        labelOf: (d) => d,
        onReorder: (_, _) {},
        moveUpLabel: 'Earlier',
        moveDownLabel: 'Later',
      ),
    );
    await tester.tap(_grip('Vehicle logbook'));
    await tester.pumpAndSettle();
    expect(find.text('Earlier'), findsOneWidget);
    expect(find.text('Later'), findsOneWidget);
  });

  for (final (locale, text) in const [
    (Locale('en'), 1.0),
    (Locale('de'), 1.5),
    (Locale('ar'), 2.0),
  ]) {
    for (final width in const [320.0, 390.0, 800.0]) {
      testWidgets('a row fits at ${width.toInt()}, ${locale.languageCode}, '
          '${(text * 100).toInt()}%', (tester) async {
        await _show(
          tester,
          _Documents(three()),
          width: width,
          text: text,
          locale: locale,
        );
        expect(tester.takeException(), isNull);
        const DesignOverflowCheck(label: 'Civic')
            .check(tester.element(find.byType(CivicReorderableList<String>)))
            .verify();
        final rtl = locale.languageCode == 'ar';
        final words = tester.getRect(find.text('Photo ID'));
        final grip = tester.getRect(_grip('Photo ID'));
        expect(
          rtl ? grip.right <= words.left : words.right <= grip.left,
          isTrue,
        );
        await tester.tap(_grip('Photo ID'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  }
}

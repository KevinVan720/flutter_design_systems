/// A test for a design system's components that write a number: in a language
/// with digits of its own, such as Arabic, they must use those.
///
/// [RawWidgetsLocalizations.formatDecimal] and
/// [RawWidgetsLocalizations.formatPercent] write them.
///
/// ```dart
/// testFigures(
///   app: (child, {required brightness, required locale}) => PlannerApp(
///     brightness: brightness,
///     locale: locale,
///     home: child,
///   ),
///   parts: {
///     'meter': () => const PlannerMeter(value: .4),
///     'badge': () => const PlannerBadge(count: 12),
///   },
/// );
/// ```
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

/// Tests that each of [parts] writes its numbers in Arabic digits, on the
/// screen and for a screen reader, also while it is hovered, pressed and
/// dragged.
///
/// Each must show a number. Give it no text with a digit from 0 to 9 and no
/// number format. If it has a text field, 42 is typed into it in Arabic digits,
/// and must be accepted.
///
/// [app] puts a widget in the design system's app, in a brightness and a
/// language. [loadFonts] loads the design system's fonts.
void testFigures({
  required Widget Function(
    Widget child, {
    required Brightness brightness,
    required Locale locale,
  })
  app,
  required Map<String, Widget Function()> parts,
  Future<void> Function()? loadFonts,
}) {
  if (loadFonts != null) setUpAll(loadFonts);
  for (final MapEntry(key: name, value: build) in parts.entries) {
    testWidgets("$name: its figures stand in the reader's digits", (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(1000, 800)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final semantics = tester.ensureSemantics();
      final drawn = _DrawnText();
      addTearDown(drawn.dispose);
      const part = Key('part');
      await tester.pumpWidget(
        app(
          Center(
            child: KeyedSubtree(key: part, child: build()),
          ),
          brightness: Brightness.light,
          locale: const Locale('ar'),
        ),
      );
      final found = <String>{};
      // Not until all is still: a spinner never is.
      Future<void> read() async {
        for (var i = 0; i < 8; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        // What an unseen input holds is shown by the part over it, as a code's
        // boxes do.
        final unseen = {
          for (final input in tester.widgetList<EditableText>(
            find.byType(EditableText),
          ))
            if (input.style.color?.a == 0) input.controller.text,
        };
        found.addAll(
          drawn
              .all(tester)
              .where(
                (text) => _figure.hasMatch(text) && !unseen.contains(text),
              ),
        );
      }

      await read();
      final hand = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await hand.addPointer(location: Offset.zero);
      final middle = tester.getCenter(find.byKey(part));
      await hand.moveTo(middle);
      await read();
      await hand.down(middle);
      await read();
      await hand.moveBy(const Offset(24, 0));
      await read();
      await hand.up();
      await read();
      await hand.removePointer();
      final entry = find.descendant(
        of: find.byKey(part),
        matching: find.byWidgetPredicate(
          (widget) => widget is EditableText && !widget.readOnly,
        ),
      );
      if (entry.evaluate().isNotEmpty) {
        final words = RawWidgetsLocalizations.forLocale(const Locale('ar'));
        await tester.enterText(entry.first, words.formatDecimal(42));
        final typed = tester.widget<EditableText>(entry.first).controller.text;
        expect(
          words.parseDecimal(typed),
          42,
          reason: "a part typed in takes the reader's digits",
        );
        await read();
      }
      await tester.pumpWidget(const SizedBox());
      semantics.dispose();
      expect(found, isNotEmpty, reason: 'the part writes no figure');
      expect(
        found.where(_latin.hasMatch),
        isEmpty,
        reason: 'digits of another language, beside: ${found.join(' | ')}',
      );
    });
  }
}

final RegExp _latin = RegExp('[0-9]');
final RegExp _figure = RegExp(r'\p{Nd}', unicode: true);

// The text on the screen and in the semantics tree, and what custom painters
// draw: the text painters laid out while a frame is painted, or kept for it.
class _DrawnText {
  _DrawnText() {
    FlutterMemoryAllocations.instance.addListener(_note);
  }

  final Set<TextPainter> _kept = {};
  final Set<String> _painted = {};

  void dispose() => FlutterMemoryAllocations.instance.removeListener(_note);

  void _note(ObjectEvent event) {
    if (event.object case final TextPainter painter) {
      if (event is ObjectCreated) {
        _kept.add(painter);
      } else if (event is ObjectDisposed) {
        _kept.remove(painter);
        // One made for a single frame goes with it.
        if (_painting) _painted.add(painter.plainText);
      }
    }
  }

  static bool get _painting {
    var painting = false;
    void visit(PipelineOwner owner) {
      painting = painting || owner.debugDoingPaint;
      owner.visitChildren(visit);
    }

    visit(RendererBinding.instance.rootPipelineOwner);
    return painting;
  }

  Iterable<String> all(WidgetTester tester) sync* {
    yield* _painted;
    _painted.clear();
    for (final painter in _kept) {
      if (painter.text != null) yield painter.plainText;
    }
    for (final view in tester.binding.renderViews) {
      final root = view.owner?.semanticsOwner?.rootSemanticsNode;
      if (root != null) yield* _said(root);
    }
  }

  static Iterable<String> _said(SemanticsNode node) sync* {
    final data = node.getSemanticsData();
    yield data.label;
    if (data.role != SemanticsRole.progressBar) yield data.value;
    yield data.increasedValue;
    yield data.decreasedValue;
    yield data.hint;
    yield data.tooltip;
    final children = <SemanticsNode>[];
    node.visitChildren((child) {
      children.add(child);
      return true;
    });
    for (final child in children) {
      yield* _said(child);
    }
  }
}

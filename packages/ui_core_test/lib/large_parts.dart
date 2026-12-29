/// Tests a design system runs on its large parts: those it draws on ui_core's
/// [RawSlideToConfirm], [RawHoldToConfirm], [RawMentions], [RawThumbnail] with
/// [RawImageViewerRoute], [RawBoard] and [RawPartsMeter], on a text field's
/// [RawTextField.suggestion] and on a table's [RawDataTable.detailBuilder].
///
/// ui_core's own tests hold how the parts behave. These hold what a design
/// system's drawing can take away from it: a knob that runs the wrong way in
/// Arabic, a list that leaves a small screen, suggested words that move the
/// line, words cut off in large text, movement under Reduce Motion.
///
/// ```dart
/// testLargeParts(
///   LargeParts(
///     app: (child, {required brightness, required locale}) => PlannerApp(
///       brightness: brightness,
///       locale: locale,
///       home: child,
///     ),
///     slideToConfirm: (label, onConfirm) =>
///         PlannerSlideToConfirm(label: label, onConfirm: onConfirm),
///   ),
/// );
/// ```
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'src/checks.dart';
import 'src/internal/drawn_pixels.dart';

/// A design system's large parts, each as a test asks for it; a part it has
/// not, null, is not tested.
class LargeParts {
  /// The parts of one design system.
  const LargeParts({
    required this.app,
    this.slideToConfirm,
    this.slideFillInset = 0,
    this.slideKnobLikeTrack = false,
    this.holdToConfirm,
    this.mentions,
    this.thumbnail,
    this.board,
    this.textField,
    this.textArea,
    this.composer,
    this.dataTable,
    this.meter,
  });

  /// The design system's app round `child`, in `brightness` and `locale`: one
  /// that supports every locale of [RawWidgetsLocalizations.supportedLocales],
  /// with a navigator.
  final Widget Function(
    Widget child, {
    required Brightness brightness,
    required Locale locale,
  })
  app;

  /// Its part on [RawSlideToConfirm].
  final Widget Function(String label, FutureOr<void> Function() onConfirm)?
  slideToConfirm;

  /// How far what fills the track of [slideToConfirm] stands from the track's
  /// edge; null where nothing fills behind the knob.
  final double? slideFillInset;

  /// Whether the knob of [slideToConfirm], held, has the empty track's colour
  /// in it: where it stands is then not taken for track.
  final bool slideKnobLikeTrack;

  /// Its part on [RawHoldToConfirm].
  final Widget Function(String label, FutureOr<void> Function() onConfirm)?
  holdToConfirm;

  /// Its part on [RawMentions] round `child`, which holds a [textArea] or a
  /// [textField].
  final Widget Function(List<RawMentionTrigger> triggers, Widget child)?
  mentions;

  /// Its part on [RawThumbnail], which opens its image viewer.
  final Widget Function(List<RawViewerImage> images, int index)? thumbnail;

  /// Its part on [RawBoard], what is in a card from `itemBuilder`.
  final Widget Function(
    List<RawBoardColumn<String>> columns,
    ValueChanged<RawBoardMove<String>>? onMove,
    bool Function(RawBoardMove<String> move)? canMove,
    Widget Function(BuildContext context, String item) itemBuilder,
  )?
  board;

  /// Its text field of one line, named `label`.
  final Widget Function(
    String label,
    TextEditingController controller,
    String? suggestion,
  )?
  textField;

  /// Its text field of several lines.
  final Widget Function(
    String label,
    TextEditingController controller,
    String? suggestion,
  )?
  textArea;

  /// Its composer.
  final Widget Function(TextEditingController controller, String? suggestion)?
  composer;

  /// Its table on [RawDataTable], a cell's words from the row.
  final Widget Function(
    RawDataTableController<String> controller,
    Widget? Function(BuildContext context, String row) detailBuilder,
  )?
  dataTable;

  /// Its meter on [RawPartsMeter], with the names below it.
  final Widget Function(
    List<RawMeterPart> parts,
    double total,
    String freeLabel,
    String Function(double value) formatValue,
    ValueChanged<int?> onActivePartChanged,
  )?
  meter;
}

/// Defines the tests of [parts], to call from a test's `main`.
///
/// [loadFonts] loads the design system's own fonts first; without it the text
/// is set in the test's font, whose letters are all an em wide.
void testLargeParts(LargeParts parts, {Future<void> Function()? loadFonts}) {
  if (loadFonts != null) setUpAll(loadFonts);
  final t = _Tests(parts);
  if (parts.slideToConfirm case final build?) {
    t.slide(build);
    if (parts.slideFillInset case final inset?) {
      t.slideFill(build, inset, likeTrack: parts.slideKnobLikeTrack);
    }
  }
  if (parts.holdToConfirm case final build?) t.hold(build);
  if (parts.mentions case final build?) t.mentions(build);
  if (parts.thumbnail case final build?) t.viewer(build);
  if (parts.board case final build?) t.board(build);
  for (final (name, build) in [
    ('text field', parts.textField),
    ('text area', parts.textArea),
  ]) {
    if (build == null) continue;
    t.suggestion(name, (text, words) => build('Reply', text, words));
  }
  if (parts.composer case final build?) t.suggestion('composer', build);
  if (parts.dataTable case final build?) t.table(build);
  if (parts.meter case final build?) t.meter(build);
}

const _en = Locale('en'), _de = Locale('de'), _ar = Locale('ar');
const _phone = Size(320, 720), _desk = Size(1100, 800);

// Words of ui_core's own, in the capitals a design system sets them in.
Finder _said(String words) => find.textContaining(
  RegExp('^${RegExp.escape(words)}\$', caseSensitive: false),
);

// The words among others or alone, however the design system letters them.
Finder _among(String words) =>
    find.textContaining(RegExp(RegExp.escape(words), caseSensitive: false));

// What a screen reader calls [name], by its label or its tooltip.
Finder _named(String name) => find.byElementPredicate((element) {
  if (element is! RenderObjectElement) return false;
  final node = element.renderObject.debugSemantics;
  if (node == null) return false;
  final said = node.getSemanticsData();
  return [said.label, said.tooltip].contains(name);
}, description: 'named "$name"');

// A name the design system may write in capitals.
Finder _heading(String name) => find.byWidgetPredicate(
  (widget) =>
      widget is Text && widget.data?.toLowerCase() == name.toLowerCase(),
  description: 'heading "$name"',
);

// The words that stand on two lines with a line's end inside them, though a
// phone 320 wide has room for them whole.
List<String> _tornWords(WidgetTester tester) => [
  for (final paragraph
      in tester.allRenderObjects.whereType<RenderParagraph>().toSet())
    if (paragraph.hasSize && !paragraph.debugNeedsLayout)
      for (final word in RegExp(
        r'[^\s\-–/]+',
      ).allMatches(paragraph.text.toPlainText()))
        if (paragraph.getBoxesForSelection(
              TextSelection(baseOffset: word.start, extentOffset: word.end),
            )
            case final boxes
            when boxes.map((box) => box.top.round()).toSet().length > 1 &&
                boxes.fold(0.0, (sum, box) => sum + box.right - box.left) < 200)
          word[0]!,
];

class _Tests {
  const _Tests(this.parts);

  final LargeParts parts;

  Widget page(
    Widget child, {
    Brightness brightness = Brightness.light,
    Locale locale = _en,
    double scale = 1,
    bool still = false,
  }) => MediaQuery(
    data: MediaQueryData.fromView(
      WidgetsBinding.instance.platformDispatcher.views.first,
    ).copyWith(textScaler: TextScaler.linear(scale), disableAnimations: still),
    child: parts.app(
      Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(scale),
            disableAnimations: still,
          ),
          child: Align(
            alignment: Alignment.topCenter,
            child: Padding(padding: const EdgeInsets.all(12), child: child),
          ),
        ),
      ),
      brightness: brightness,
      locale: locale,
    ),
  );

  static void sized(WidgetTester tester, Size size) {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  // Large text on a small phone, in the language with the longest words and in
  // one that runs right to left, light and dark: nothing overflows, no word is
  // torn.
  void fits(
    String name,
    Widget Function() build, {
    Future<void> Function(WidgetTester tester)? then,
  }) {
    for (final (locale, brightness) in [
      (_en, Brightness.light),
      (_de, Brightness.dark),
      (_ar, Brightness.light),
      (_ar, Brightness.dark),
    ]) {
      testWidgets('$name: fits 320 wide in text twice as large, '
          '${locale.languageCode}, ${brightness.name}', (tester) async {
        sized(tester, _phone);
        await tester.pumpWidget(
          page(build(), locale: locale, brightness: brightness, scale: 2),
        );
        await tester.pumpAndSettle();
        await then?.call(tester);
        expect(tester.takeException(), isNull);
        expect(_tornWords(tester), isEmpty);
      });
    }
  }

  // Drags with a mouse in small steps, as a hand does.
  static Future<TestGesture> drag(
    WidgetTester tester,
    Offset from,
    Offset by, {
    PointerDeviceKind kind = PointerDeviceKind.mouse,
  }) async {
    final hand = await tester.startGesture(from, kind: kind);
    for (var i = 0; i < 12; i++) {
      await hand.moveBy(by / 12);
      await tester.pump(const Duration(milliseconds: 16));
    }
    return hand;
  }

  void slide(Widget Function(String, FutureOr<void> Function()) build) {
    for (final locale in [_en, _ar]) {
      testWidgets('slide to confirm: the knob goes with the finger, back when '
          'let go early and to the end, ${locale.languageCode}', (
        tester,
      ) async {
        sized(tester, const Size(402, 800));
        var count = 0;
        await tester.pumpWidget(
          page(build('Slide to pay', () => count++), locale: locale),
        );
        await tester.pumpAndSettle();
        final track = tester.getRect(find.byType(RawSlideToConfirm));
        expect(track.width, 402 - 2 * 12, reason: 'as wide as it may be');
        final rtl = locale == _ar;
        final knob = Offset(
          rtl ? track.right - track.height / 2 : track.left + track.height / 2,
          track.center.dy,
        );
        final all = Offset(rtl ? -track.width : track.width, 0);
        var hand = await drag(
          tester,
          knob,
          all * .4,
          kind: PointerDeviceKind.touch,
        );
        await hand.up();
        await tester.pumpAndSettle();
        expect(count, 0, reason: 'let go early');
        hand = await drag(tester, knob, all, kind: PointerDeviceKind.touch);
        await hand.up();
        await tester.pumpAndSettle();
        expect(count, 1);
      });
    }

    testWidgets('slide to confirm: one press does nothing, a press on the '
        'knob and one at the end confirm', (tester) async {
      sized(tester, const Size(402, 800));
      var count = 0;
      await tester.pumpWidget(page(build('Slide to pay', () => count++)));
      await tester.pumpAndSettle();
      final track = tester.getRect(find.byType(RawSlideToConfirm));
      final knob = track.centerLeft + Offset(track.height / 2, 0);
      final end = track.centerRight - Offset(track.height / 2, 0);
      await tester.tapAt(end);
      await tester.pumpAndSettle();
      expect(count, 0, reason: 'the end alone');
      await tester.tapAt(knob);
      await tester.pump(const Duration(milliseconds: 500));
      expect(count, 0, reason: 'the knob alone');
      await tester.tapAt(end);
      await tester.pump(const Duration(milliseconds: 500));
      expect(count, 1);
      await tester.pumpAndSettle();
    });

    testWidgets('slide to confirm: a press on the track shows the knob, and a '
        'mouse sees what takes it', (tester) async {
      sized(tester, const Size(402, 800));
      final semantics = tester.ensureSemantics();
      var count = 0;
      final shot = GlobalKey();
      final widget = page(
        RepaintBoundary(key: shot, child: build('Slide to pay', () => count++)),
      );
      for (final check in const [
        DesignTapTargetCheck(label: 'the slide'),
        DesignCursorCheck(label: 'the slide'),
        DesignDragCursorCheck(label: 'the slide'),
      ]) {
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(widget);
        await tester.pumpAndSettle();
        expect(await tester.runDesignCheck(check), hasNoDesignProblems);
      }
      semantics.dispose();
      // The last check slid it to its end.
      count = 0;
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(widget);
      await tester.pumpAndSettle();
      Future<List<int>> drawn() async {
        final pixels = await DrawnPixels.read(
          shot.currentContext!.findRenderObject()! as RenderRepaintBoundary,
          1,
          tester.runAsync,
        );
        return pixels.bytes.buffer.asUint8List();
      }

      final rest = await drawn();
      await tester.tapAt(tester.getCenter(find.byType(RawSlideToConfirm)));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 120));
      expect(
        listEquals(await drawn(), rest),
        isFalse,
        reason: 'the track answers a press',
      );
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      expect(count, 0);
    });

    testWidgets('slide to confirm: back again after a failure', (tester) async {
      sized(tester, const Size(402, 800));
      await tester.pumpWidget(
        page(
          build('Slide to pay', () async {
            await Future<void>.delayed(const Duration(milliseconds: 300));
            throw StateError('no');
          }),
        ),
      );
      await tester.pumpAndSettle();
      final track = tester.getRect(find.byType(RawSlideToConfirm));
      final knob = track.centerLeft + Offset(track.height / 2, 0);
      final hand = await drag(tester, knob, Offset(track.width, 0));
      await hand.up();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(seconds: 6));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isA<StateError>());
      expect(_said('Slide to pay'), findsWidgets);
      expect(tester.getRect(find.byType(RawSlideToConfirm)), track);
    });

    testWidgets('slide to confirm: words that find no room in the middle take '
        'what is free beside the knob', (tester) async {
      sized(tester, _phone);
      const label = 'Slide to pay \$48.00';
      await tester.pumpWidget(
        page(SizedBox(width: 264, child: build(label, () {}))),
      );
      await tester.pumpAndSettle();
      final words = tester
          .renderObjectList<RenderParagraph>(
            find.descendant(
              of: find.byType(RawSlideToConfirm),
              matching: find.byType(RichText),
            ),
          )
          .firstWhere(
            (words) =>
                words.text.toPlainText().toLowerCase() == label.toLowerCase(),
          );
      final boxes = words.getBoxesForSelection(
        const TextSelection(baseOffset: 0, extentOffset: label.length),
      );
      expect(
        {for (final box in boxes) box.top.round()},
        hasLength(1),
        reason: 'on one line',
      );
    });

    fits('slide to confirm', () => build('Zum Bezahlen schieben', () {}));
  }

  // What the knob leaves behind it, read from what is drawn: the track's own
  // colour doesn't show between the knob's two sides, over and under it, nor
  // anywhere once the knob is at the end.
  void slideFill(
    Widget Function(String, FutureOr<void> Function()) build,
    double inset, {
    required bool likeTrack,
  }) {
    for (final locale in [_en, _ar]) {
      testWidgets(
        "slide to confirm: what is filled goes to the knob's far side "
        'and at the end is the whole track, ${locale.languageCode}',
        (tester) async {
          sized(tester, const Size(402, 800));
          final work = Completer<void>();
          final shot = GlobalKey();
          await tester.pumpWidget(
            page(
              RepaintBoundary(
                key: shot,
                // Seen in the round corners, it is no track.
                child: ColoredBox(
                  color: const Color(0xFF00B050), // [_Track._page]
                  child: build('Pay', () => work.future),
                ),
              ),
              locale: locale,
            ),
          );
          await tester.pumpAndSettle();
          final slide = find.byType(RawSlideToConfirm);
          final part = tester.getRect(slide);
          final extent = tester.widget<RawSlideToConfirm>(slide).thumbExtent;
          final way = part.width - extent;
          final rtl = locale == _ar;
          Future<_Track> read() => _Track.read(tester, shot, slide, rtl: rtl);
          // A sign that turns never settles by itself.
          Future<void> settle([int tenths = 5]) async {
            for (var i = 0; i < tenths; i++) {
              await tester.pump(const Duration(milliseconds: 100));
            }
          }

          final rest = await read();
          final empty = rest.commonest(
            Rect.fromLTRB(
              extent + 8,
              part.height * .3,
              part.width - 12,
              part.height * .7,
            ),
          );
          final track = rest.boxOf(empty).deflate(inset);
          final middle = track.center.dy;
          // The knob at rest, row by row. Only one with the track's colour in it
          // is left out of what is measured: what another leaves free is track.
          final knob = rest.knobIn(
            Rect.fromLTWH(0, track.top, extent, track.height),
            empty,
          );

          final plain =
              rest.unfilled(
                rest,
                empty,
                Rect.fromCenter(
                  center: Offset(extent / 2, middle),
                  width: extent * .6,
                  height: extent * .6,
                ),
              ) !=
              null;
          final moving = plain || likeTrack ? knob : null;
          final square = rest.hasCorners(track, empty);

          final hand = await tester.startGesture(
            part.topLeft +
                Offset(rtl ? part.width - extent / 2 : extent / 2, middle),
            kind: PointerDeviceKind.mouse,
          );
          var gone = 0.0;
          for (final share in [.1, .25, .4, .6, .75, .9]) {
            final by = way * share - gone;
            gone = way * share;
            await hand.moveBy(Offset(rtl ? -by : by, 0));
            await settle();
            final round = math.min(extent, track.height) / 2;
            expect(
              rest.unfilled(
                await read(),
                empty,
                // To the knob's far edge, a little inside its own extent.
                Rect.fromLTRB(
                  gone,
                  track.top,
                  gone + extent - inset - 3,
                  track.bottom,
                ),
                knob: moving,
                at: gone,
                // The filled piece may end in a round of its own.
                within: square
                    ? null
                    : (Offset(gone + extent / 2, middle), round),
              ),
              isNull,
              reason:
                  'track that is not filled by the knob at $share of its way',
            );
          }
          await hand.moveBy(Offset((rtl ? -1 : 1) * (way - gone + 8), 0));
          await settle();
          expect(
            rest.unfilled(await read(), empty, track, knob: moving, at: way),
            isNull,
            reason: 'track that is not filled with the knob at the end',
          );
          await hand.up();
          for (final (state, next) in [
            ('while it works', work.complete),
            ('once it is done', () {}),
          ]) {
            await settle(12);
            expect(
              rest.unfilled(await read(), empty, track, knob: knob, at: way),
              isNull,
              reason: 'track that is not filled $state',
            );
            next();
          }
          await tester.pumpAndSettle();
        },
      );
    }
  }

  void hold(Widget Function(String, FutureOr<void> Function()) build) {
    testWidgets('hold to confirm: a short press does nothing and says so, a '
        'long one confirms', (tester) async {
      sized(tester, const Size(402, 800));
      var count = 0;
      await tester.pumpWidget(page(build('Hold to delete', () => count++)));
      await tester.pumpAndSettle();
      final button = find.byType(RawHoldToConfirm);
      final size = tester.getSize(button);
      var hand = await tester.startGesture(tester.getCenter(button));
      await tester.pump(const Duration(milliseconds: 200));
      await hand.up();
      await tester.pump(const Duration(milliseconds: 50));
      expect(count, 0);
      expect(_said('Keep holding'), findsWidgets);
      expect(
        tester.getSize(button).height,
        size.height,
        reason: 'its height stays',
      );
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      hand = await tester.startGesture(tester.getCenter(button));
      for (var i = 0; i < 100; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      await hand.up();
      await tester.pumpAndSettle();
      expect(count, 1);
    });

    fits('hold to confirm', () => build('Zum Löschen halten', () {}));
  }

  void mentions(Widget Function(List<RawMentionTrigger>, Widget) build) {
    final field = (parts.textArea ?? parts.textField)!;
    const people = [
      RawMentionTrigger(
        '@',
        label: 'People',
        options: [
          RawMentionOption(
            '@Ada Lovelace',
            title: 'Ada Lovelace',
            subtitle: 'Printing',
            value: 1,
          ),
          RawMentionOption('@Bo Lind', title: 'Bo Lind', value: 2),
        ],
      ),
      RawMentionTrigger(
        '/',
        options: [
          RawMentionOption.list(
            'Priority',
            options: [RawMentionOption('High'), RawMentionOption('Low')],
          ),
        ],
      ),
    ];
    RawMentionsController text() {
      final text = RawMentionsController();
      addTearDown(text.dispose);
      return text;
    }

    testWidgets('mentions: typing narrows the list, Enter puts one piece in '
        'its own colour into the text', (tester) async {
      sized(tester, const Size(402, 800));
      final comment = text();
      await tester.pumpWidget(
        page(build(people, field('Comment', comment, null))),
      );
      await tester.showKeyboard(find.byType(RawTextField));
      await tester.enterText(find.byType(RawTextField), '@');
      await tester.pumpAndSettle();
      expect(find.text('Ada Lovelace'), findsOneWidget);
      expect(_heading('People'), findsOneWidget);
      await tester.enterText(find.byType(RawTextField), '@bo');
      await tester.pumpAndSettle();
      expect(find.text('Ada Lovelace'), findsNothing);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(comment.mentions.single.value, 2);
      expect(find.text('Bo Lind'), findsNothing, reason: 'the list is shut');
      TextStyle? styleOf(String words) {
        TextStyle? found;
        tester
            .state<EditableTextState>(
              find.byWidgetPredicate((w) => w is EditableText),
            )
            .renderEditable
            .text!
            .visitChildren((span) {
              if (span is! TextSpan || span.text != words) return true;
              found = span.style;
              return false;
            });
        return found;
      }

      expect(styleOf('@Bo Lind')?.color, isNotNull);
    });

    fits(
      'mentions',
      () => build(people, field('Kommentar', text(), null)),
      then: (tester) async {
        await tester.showKeyboard(find.byType(RawTextField));
        await tester.enterText(find.byType(RawTextField), '@');
        await tester.pumpAndSettle();
        for (final name in ['Ada Lovelace', 'Bo Lind']) {
          final row = tester.getRect(find.text(name));
          expect(row.left, greaterThanOrEqualTo(0));
          expect(row.right, lessThanOrEqualTo(_phone.width));
        }
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(find.text('Bo Lind'), findsNothing);
      },
    );
  }

  void viewer(Widget Function(List<RawViewerImage>, int) build) {
    const river = Color(0xFFB05A3C);
    RawViewerImage picture(String title, Color color) => RawViewerImage.builder(
      (context) => ColoredBox(color: color),
      size: const Size(1200, 800),
      title: title,
      caption: 'Yellowstone',
    );
    final images = [
      picture('River at sunset', river),
      picture('Bison calf', const Color(0xFF7A8450)),
      picture('Geyser', const Color(0xFF3C6EB0)),
    ];
    Widget small([int index = 0]) =>
        SizedBox(width: 150, height: 100, child: build(images, index));

    testWidgets('image viewer: opens from its small picture, shows its title '
        'and its place, closes with Escape', (tester) async {
      sized(tester, _desk);
      await tester.pumpWidget(page(small()));
      await tester.pumpAndSettle();
      final thumbnail = tester.getRect(find.byType(RawThumbnail));
      await tester.tap(find.byType(RawThumbnail));
      await tester.pumpAndSettle();
      expect(_among('River at sunset'), findsOneWidget);
      expect(_among('1 of 3'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(_among('Bison calf'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(_among('Bison calf'), findsNothing);
      expect(tester.getRect(find.byType(RawThumbnail)), thumbnail);
    });

    testWidgets('image viewer: a button closes it, each has a name', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      sized(tester, _desk);
      await tester.pumpWidget(page(small()));
      await tester.pumpAndSettle();
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(
        location: tester.getCenter(find.byType(RawThumbnail)),
      );
      addTearDown(mouse.removePointer);
      await tester.pump();
      await tester.tap(
        find.byType(RawThumbnail),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pumpAndSettle();
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await tester.tap(_named('Close').last, kind: PointerDeviceKind.mouse);
      await tester.pumpAndSettle();
      expect(_among('1 of 3'), findsNothing);
      handle.dispose();
    });

    testWidgets('image viewer: open at once under Reduce Motion', (
      tester,
    ) async {
      sized(tester, _desk);
      await tester.pumpWidget(page(small(), still: true));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(RawThumbnail));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 20));
      List<Rect> pictures() => [
        for (final e
            in find
                .byWidgetPredicate((w) => w is ColoredBox && w.color == river)
                .evaluate())
          if (tester.getRect(find.byElementPredicate((other) => other == e))
              case final rect when rect.width > 600)
            rect,
      ];
      final at = pictures();
      expect(at, hasLength(1), reason: 'open at once');
      await tester.pumpAndSettle();
      expect(pictures(), at, reason: 'nothing travels');
    });

    fits(
      'image viewer',
      small,
      then: (tester) async {
        await tester.tap(find.byType(RawThumbnail));
        await tester.pumpAndSettle();
        final title = tester.getRect(_among('River at sunset').last);
        expect(title.left, greaterThanOrEqualTo(0));
        expect(title.right, lessThanOrEqualTo(_phone.width));
      },
    );
  }

  void board(
    Widget Function(
      List<RawBoardColumn<String>>,
      ValueChanged<RawBoardMove<String>>?,
      bool Function(RawBoardMove<String>)?,
      Widget Function(BuildContext, String),
    )
    build,
  ) {
    Widget live(
      Map<String, List<String>> lists, {
      bool Function(RawBoardMove<String>)? canMove,
      Widget Function(String name)? trailing,
      Widget Function(BuildContext, String)? itemBuilder,
    }) => StatefulBuilder(
      builder: (context, setState) => build(
        [
          for (final MapEntry(key: name, value: items) in lists.entries)
            RawBoardColumn(
              id: name,
              label: name,
              items: items,
              trailing: trailing?.call(name),
            ),
        ],
        (move) => setState(() {
          lists[move.from.column]!.remove(move.item);
          lists[move.to.column]!.insert(move.to.index, move.item);
        }),
        canMove,
        itemBuilder ?? (context, item) => Text(item),
      ),
    );
    Map<String, List<String>> lists() => {
      'To do': ['Order paper', 'Write the invitation'],
      'Review': ['New price list'],
      'Done': [],
    };

    testWidgets('board: a card goes with the mouse into another column, and '
        'back where it is refused', (tester) async {
      sized(tester, _desk);
      final now = lists();
      await tester.pumpWidget(
        page(live(now, canMove: (move) => move.to.column != 'Done')),
      );
      await tester.pumpAndSettle();
      final card = tester.getCenter(find.text('Order paper'));
      final over = tester.getCenter(find.text('New price list'));
      var hand = await drag(tester, card, over - card);
      await tester.pumpAndSettle();
      await hand.up();
      await tester.pumpAndSettle();
      expect(now['To do'], ['Write the invitation']);
      expect(now['Review'], contains('Order paper'));
      final again = tester.getCenter(find.text('Order paper'));
      hand = await drag(
        tester,
        again,
        Offset(tester.getCenter(_heading('Done')).dx - again.dx, 0),
      );
      await hand.up();
      await tester.pumpAndSettle();
      expect(now['Done'], isEmpty, reason: 'refused');
      expect(find.text('Order paper'), findsOneWidget);
    });

    testWidgets('board: by the keyboard, at once under Reduce Motion', (
      tester,
    ) async {
      sized(tester, _desk);
      final now = lists();
      await tester.pumpWidget(page(live(now), still: true));
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 20));
      expect(now['Review'], contains('Order paper'));
      List<Offset> cards() => [
        for (final item in now.values.expand((i) => i))
          tester.getCenter(find.text(item)),
      ];
      final at = cards();
      await tester.pumpAndSettle();
      // A card that gives under a press comes up from it.
      for (final (i, place) in cards().indexed) {
        expect(
          (place - at[i]).distance,
          lessThan(4),
          reason: 'nothing travels',
        );
      }
    });

    testWidgets('board: what is in a card keeps its state as the card is '
        'pointed at, pressed and focused', (tester) async {
      sized(tester, _desk);
      final now = lists();
      await tester.pumpWidget(
        page(
          live(
            now,
            itemBuilder: (context, item) => Row(
              children: [
                Expanded(child: Text(item)),
                StatefulBuilder(
                  key: ValueKey('in $item'),
                  builder: (context, _) => const SizedBox.square(dimension: 24),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final inside = find.byKey(const ValueKey('in Order paper'));
      final state = tester.state(inside);
      Future<void> stays(String when) async {
        await tester.pump(const Duration(milliseconds: 60));
        expect(tester.state(inside), same(state), reason: when);
        await tester.pumpAndSettle();
        expect(tester.state(inside), same(state), reason: when);
      }

      final at = tester.getCenter(inside);
      final hand = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await hand.addPointer(location: Offset.zero);
      addTearDown(hand.removePointer);
      await hand.moveTo(at);
      await stays('pointed at');
      await hand.down(at);
      await stays('pressed');
      await hand.up();
      await stays('let go');
      await hand.moveTo(const Offset(1090, 790));
      await stays('left');
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await stays('focused');
    });

    testWidgets('board: Tab goes from a card to its own button, then to the '
        'next column, and Shift+Tab back', (tester) async {
      sized(tester, _desk);
      final now = lists();
      final nodes = <String, FocusNode>{
        for (final name in [...now.keys, ...now.values.expand((i) => i)])
          name: FocusNode(debugLabel: name),
      };
      for (final node in nodes.values) {
        addTearDown(node.dispose);
      }
      final pressed = <String>[];
      Widget button(String name) => RawButton(
        focusNode: nodes[name],
        onPressed: () => pressed.add(name),
        semanticLabel: 'More',
        builder: (context, _, _) => const SizedBox.square(dimension: 24),
      );
      await tester.pumpWidget(
        page(
          live(
            now,
            trailing: button,
            itemBuilder: (context, item) => Row(
              children: [
                Expanded(child: Text(item)),
                button(item),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      nodes['To do']!.requestFocus();
      await tester.pump();
      Future<void> tab() async {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
      }

      await tab();
      final card = FocusManager.instance.primaryFocus!;
      // To another card and back.
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      expect(card.hasFocus, isFalse);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pumpAndSettle();
      expect(card.hasPrimaryFocus, isTrue);
      await tab();
      expect(nodes['Order paper']!.hasPrimaryFocus, isTrue);
      expect(card.hasFocus, isTrue, reason: 'the button is in the card');
      // The button's own keys: the card stays where it is.
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(pressed, ['Order paper', 'Order paper']);
      expect(now, lists());
      await tab();
      expect(nodes['Review']!.hasPrimaryFocus, isTrue);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tab();
      expect(nodes['Order paper']!.hasPrimaryFocus, isTrue);
      await tab();
      expect(card.hasPrimaryFocus, isTrue);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    });

    testWidgets("board: the counts in Arabic stand in the reader's digits", (
      tester,
    ) async {
      sized(tester, _desk);
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(page(live(lists()), locale: _ar));
      await tester.pumpAndSettle();
      final latin = RegExp('[0-9]');
      expect(find.textContaining(latin), findsNothing);
      expect(find.bySemanticsLabel(latin), findsNothing);
      semantics.dispose();
    });

    for (final brightness in Brightness.values) {
      testWidgets('board: a card that scrolls out stays inside its column, '
          '${brightness.name}', (tester) async {
        sized(tester, const Size(700, 500));
        const frame = Key('frame');
        // The page alone, an empty column on it, and one with more cards than
        // it shows: past the column's corners the page stays as it was.
        Future<void> show(Widget child) async {
          await tester.pumpWidget(
            RepaintBoundary(
              key: frame,
              child: page(child, brightness: brightness),
            ),
          );
          await tester.pumpAndSettle();
        }

        Future<DrawnPixels> read() => DrawnPixels.read(
          tester.renderObject(find.byKey(frame)),
          2,
          tester.runAsync,
        );
        await show(const SizedBox.expand());
        final bare = await read();
        await show(live({'To do': []}));
        final empty = await read();
        await show(
          live({
            'To do': [for (var i = 0; i < 24; i++) 'Order paper $i'],
          }),
        );
        final list = find.byWidgetPredicate(
          (widget) =>
              widget is Scrollable &&
              axisDirectionToAxis(widget.axisDirection) == Axis.vertical,
        );
        final column = tester.getRect(list);
        // From the column's two lower corners, inwards and up.
        final corners = [(column.bottomLeft, 1), (column.bottomRight, -1)];
        int at(DrawnPixels image, (Offset, int) corner, Offset point) =>
            image.pixelAt(
              corner.$1.dx + corner.$2 * point.dx,
              corner.$1.dy - point.dy,
            );
        bool isPage(Offset point) => corners.every(
          (corner) => DrawnPixels.alike(
            at(empty, corner, point),
            at(bare, corner, point),
            by: 3,
          ),
        );
        // Where the page shows past both corners, line by line from the outside;
        // nowhere where a column has no face of its own. The pixels along the
        // edge are part column.
        final outside = [
          if (!isPage(const Offset(30.25, 30.25)))
            for (var y = .25; y < 30; y += .5)
              for (
                var x = .25;
                x < 30 &&
                    [
                      Offset(x, y),
                      Offset(x + .5, y),
                      Offset(x, y + .5),
                      Offset(x + .5, y + .5),
                    ].every(isPage);
                x += .5
              )
                Offset(x, y),
        ];
        final past = <Offset>{};
        for (var i = 0; i < 4; i++) {
          tester.state<ScrollableState>(list).position.jumpTo(200 + 17.0 * i);
          await tester.pumpAndSettle();
          final full = await read();
          for (final corner in corners) {
            for (final point in outside) {
              if (!DrawnPixels.alike(
                at(full, corner, point),
                at(empty, corner, point),
                by: 24,
              )) {
                past.add(point);
              }
            }
          }
        }
        expect(
          past,
          isEmpty,
          reason: "cards stand past the column's round corners",
        );
      });
    }

    testWidgets('board: on a phone a column takes most of the width', (
      tester,
    ) async {
      sized(tester, const Size(402, 800));
      await tester.pumpWidget(page(live(lists())));
      await tester.pumpAndSettle();
      final first = tester.getTopLeft(_heading('To do')).dx;
      final next = tester.getTopLeft(_heading('Review')).dx;
      expect(next - first, inInclusiveRange(402 * .55, 402 * .95));
    });

    fits(
      'board',
      () => live({
        'In progress': ['Order paper', 'Write the invitation'],
        'Review': ['New price list'],
      }, trailing: (_) => const SizedBox.square(dimension: 40)),
    );
  }

  void suggestion(
    String name,
    Widget Function(TextEditingController, String?) build,
  ) {
    TextEditingController text() {
      final text = TextEditingController(text: 'See');
      addTearDown(text.dispose);
      return text;
    }

    Widget live(TextEditingController reply) => ListenableBuilder(
      listenable: reply,
      builder: (context, _) => build(reply, 'See you on Monday'),
    );
    Future<void> enter(WidgetTester tester) async {
      await tester.showKeyboard(find.byType(RawTextField));
      await tester.pumpAndSettle();
    }

    testWidgets('$name: suggested words stand after the text, quieter, and '
        'leave the field as tall as it was', (tester) async {
      sized(tester, const Size(402, 800));
      final reply = text();
      await tester.pumpWidget(page(build(reply, null)));
      await enter(tester);
      final plain = tester.getSize(find.byType(RawTextField));
      await tester.pumpWidget(page(build(reply, 'See you on Monday')));
      await tester.pumpAndSettle();
      expect(tester.getSize(find.byType(RawTextField)), plain);
      final spans = <String, Color?>{};
      tester
          .state<EditableTextState>(
            find.byWidgetPredicate((w) => w is EditableText),
          )
          .renderEditable
          .text!
          .visitChildren((span) {
            if (span is TextSpan && span.text != null) {
              spans[span.text!] = span.style?.color;
            }
            return true;
          });
      expect(spans, contains(' you on Monday'));
      expect(spans[' you on Monday'], isNotNull);
      expect(spans[' you on Monday'], isNot(spans['See']));
      expect(reply.text, 'See');
    });

    testWidgets('$name: Tab takes the suggested words', (tester) async {
      sized(tester, const Size(402, 800));
      final reply = text();
      await tester.pumpWidget(page(live(reply)));
      await enter(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(reply.text, 'See you on Monday');
    });

    testWidgets(
      '$name: on a phone a button beside the words takes them',
      (tester) async {
        sized(tester, const Size(402, 800));
        final reply = text();
        await tester.pumpWidget(page(live(reply)));
        await enter(tester);
        final field = find.byType(RawTextField);
        final button = find.descendant(
          of: field,
          matching: find.byWidgetPredicate(
            (w) => w is ExcludeFocus && w.child is! RawTextField,
          ),
        );
        expect(button, findsWidgets);
        await tester.tapAt(tester.getCenter(button.last));
        await tester.pumpAndSettle();
        expect(reply.text, 'See you on Monday');
      },
      variant: const TargetPlatformVariant({
        TargetPlatform.android,
        TargetPlatform.iOS,
      }),
    );

    fits('$name with suggested words', () => live(text()), then: enter);
  }

  void table(
    Widget Function(
      RawDataTableController<String>,
      Widget? Function(BuildContext, String),
    )
    build,
  ) {
    const inside = 'Paper, ink and a day of work';
    Widget live() {
      final rows = RawDataTableController<String>(
        rows: const ['Front window', 'Cover'],
        columns: [
          RawDataColumn(id: 'name', label: 'Name', sortKey: (r) => r),
          const RawDataColumn(id: 'cost', label: 'Cost', numeric: true),
        ],
      );
      addTearDown(rows.dispose);
      return build(
        rows,
        (context, row) => row == 'Cover' ? null : const Text(inside),
      );
    }

    for (final locale in [_en, _ar]) {
      testWidgets('data table: the arrow at a row’s start opens it, '
          '${locale.languageCode}', (tester) async {
        sized(tester, _desk);
        await tester.pumpWidget(page(live(), locale: locale));
        await tester.pumpAndSettle();
        final table = tester.getRect(
          find.byWidgetPredicate((w) => w is RawDataTable<String>),
        );
        final name = tester.getRect(find.text('Front window').first);
        final rtl = locale == _ar;
        final gap = rtl ? table.right - name.right : name.left - table.left;
        expect(gap, greaterThanOrEqualTo(24), reason: 'room for the arrow');
        await tester.tapAt(
          Offset(
            rtl ? table.right - gap / 2 : table.left + gap / 2,
            name.center.dy,
          ),
        );
        await tester.pump();
        await tester.pumpAndSettle();
        expect(find.text(inside), findsOneWidget);
        final words = tester.getRect(find.text(inside));
        expect(words.top, greaterThan(name.bottom));
        expect(
          rtl ? table.right - words.right : words.left - table.left,
          lessThan(table.width / 4),
          reason: 'a few words stand at the row’s start, not in its middle',
        );
        expect(
          tester.getTopLeft(find.text('Cover').first).dy,
          greaterThanOrEqualTo(tester.getBottomLeft(find.text(inside)).dy),
        );
      });
    }

    // What is inside a row stands in view, though the columns may scroll.
    fits(
      'data table with a row open',
      live,
      then: (tester) async {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        for (var i = 0; i < 6 && find.text(inside).evaluate().isEmpty; i++) {
          final rtl =
              Directionality.of(
                tester.element(
                  find.byWidgetPredicate((w) => w is RawDataTable<String>),
                ),
              ) ==
              TextDirection.rtl;
          await tester.sendKeyEvent(
            rtl ? LogicalKeyboardKey.arrowLeft : LogicalKeyboardKey.arrowRight,
          );
          await tester.pumpAndSettle();
          if (find.text(inside).evaluate().isNotEmpty) break;
          // From a heading the first arrow may have gone to the row.
          await tester.sendKeyEvent(
            rtl ? LogicalKeyboardKey.arrowLeft : LogicalKeyboardKey.arrowRight,
          );
          await tester.pumpAndSettle();
          if (find.text(inside).evaluate().isNotEmpty) break;
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pump();
        }
        expect(find.text(inside), findsOneWidget);
        final words = tester.getRect(find.text(inside));
        expect(words.left, greaterThanOrEqualTo(0));
        expect(words.right, lessThanOrEqualTo(_phone.width));
      },
    );
  }

  void meter(
    Widget Function(
      List<RawMeterPart>,
      double,
      String,
      String Function(double),
      ValueChanged<int?>,
    )
    build,
  ) {
    const all = [
      RawMeterPart('Photos', 120),
      RawMeterPart('Videos', 60),
      RawMeterPart('Music', 20),
    ];
    Widget at(ValueChanged<int?> heard) =>
        build(all, 256, 'Free', (v) => '${v.round()} GB', heard);

    for (final locale in [_en, _ar]) {
      testWidgets('meter: each part has its name and value, and a pointer on '
          'it picks it, ${locale.languageCode}', (tester) async {
        sized(tester, const Size(402, 800));
        int? active;
        await tester.pumpWidget(page(at((i) => active = i), locale: locale));
        await tester.pumpAndSettle();
        for (final part in all) {
          expect(_heading(part.label), findsOneWidget);
          expect(find.text('${part.value.round()} GB'), findsWidgets);
        }
        final bar = tester.getRect(find.byType(RawPartsMeterBar).first);
        final rtl = locale == _ar;
        double x(double share) =>
            rtl ? bar.right - bar.width * share : bar.left + bar.width * share;
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: Offset.zero);
        addTearDown(mouse.removePointer);
        for (final (share, part) in [(.2, 0), (.6, 1), (.95, 3)]) {
          await mouse.moveTo(Offset(x(share), bar.center.dy));
          await tester.pumpAndSettle();
          expect(active, part);
        }
        await mouse.moveTo(tester.getCenter(_heading('Music')));
        await tester.pumpAndSettle();
        expect(active, 2, reason: 'its name');
      });
    }

    testWidgets('meter: coming by keyboard picks the first part, the first '
        'arrow the second, leaving lets go', (tester) async {
      sized(tester, const Size(402, 800));
      final heard = <int?>[];
      await tester.pumpWidget(page(at(heard.add)));
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(heard, [0]);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(heard, [0, 1]);
      FocusManager.instance.primaryFocus!.unfocus();
      await tester.pumpAndSettle();
      expect(heard, [0, 1, null]);
    });

    fits('meter', () => at((_) {}));
  }
}

// A slide to confirm as it is drawn, measured from the end the knob starts at.
class _Track {
  _Track._(this._pixels, this._origin, this.size, this._words, this._rtl);

  static Future<_Track> read(
    WidgetTester tester,
    GlobalKey shot,
    Finder slide, {
    required bool rtl,
  }) async {
    final boundary =
        shot.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final pixels = await DrawnPixels.read(boundary, 1, tester.runAsync);
    final part = tester.getRect(slide);
    final words = [
      for (final text in tester.renderObjectList<RenderParagraph>(
        find.descendant(of: slide, matching: find.byType(RichText)),
      ))
        // Words may lie on a patch of paper of their own, an icon does not.
        (text.localToGlobal(-part.topLeft) & text.size).inflate(
          text.text.toPlainText().length > 1 ? 16 : 3,
        ),
    ];
    return _Track._(
      pixels,
      part.topLeft - boundary.localToGlobal(Offset.zero),
      part.size,
      [
        for (final box in words)
          rtl
              ? Rect.fromLTRB(
                  part.width - box.right,
                  box.top,
                  part.width - box.left,
                  box.bottom,
                )
              : box,
      ],
      rtl,
    );
  }

  final DrawnPixels _pixels;
  final Offset _origin;
  final Size size;
  final List<Rect> _words;
  final bool _rtl;

  // Behind the part, in its round corners: no track.
  static const int _page = 0x00B050FF;

  int _at(int x, int y) => _pixels.pixelAt(
    _origin.dx + (_rtl ? size.width - 1 - x : x) + .5,
    _origin.dy + y + .5,
  );

  bool _isWord(int x, int y) =>
      _words.any((box) => box.contains(Offset(x + .5, y + .5)));

  static bool _alike(int a, int b) => DrawnPixels.alike(a, b, by: 6);

  // The colour most of [box] is, the words left out.
  int commonest(Rect box) {
    final counts = <int, int>{};
    for (var y = box.top.ceil(); y < box.bottom; y++) {
      for (var x = box.left.ceil(); x < box.right; x++) {
        if (_isWord(x, y)) continue;
        final color = _at(x, y);
        counts[color] = (counts[color] ?? 0) + 1;
      }
    }
    return counts.entries.reduce((a, b) => b.value > a.value ? b : a).key;
  }

  // The smallest box round all that is [color].
  Rect boxOf(int color) => _box(Offset.zero & size, (x, y) {
    return _alike(_at(x, y), color);
  });

  // Whether [box] is [color] up to its corners.
  bool hasCorners(Rect box, int color) =>
      _alike(_at(box.right.floor() - 3, box.top.ceil() + 2), color);

  // How far from [slot]'s start the last pixel that is not [color] stands in each
  // row, or in one of the two rows over and under it: pressed, a knob sinks a
  // little.
  Map<int, int> knobIn(Rect slot, int color) {
    final ends = <int, int>{};
    for (var y = slot.top.floor(); y < slot.bottom; y++) {
      var last = 0;
      for (var x = slot.left.floor(); x < slot.right; x++) {
        if (!_alike(_at(x, y), color)) last = x + 1;
      }
      for (var row = y - 2; row <= y + 2; row++) {
        ends[row] = math.max(ends[row] ?? 0, last);
      }
    }
    return ends;
  }

  Rect _box(Rect within, bool Function(int x, int y) isPart) {
    Rect? box;
    for (var y = within.top.floor(); y < within.bottom; y++) {
      for (var x = within.left.floor(); x < within.right; x++) {
        if (!isPart(x, y)) continue;
        final pixel = Rect.fromLTWH(x + 0, y + 0, 1, 1);
        box = box?.expandToInclude(pixel) ?? pixel;
      }
    }
    return box ?? within;
  }

  // What of [box] is the track's [empty] colour here at rest and in [now] too, in
  // lines of 8 pixels and more, across or down: hatching leaves less between two
  // strokes. Null when nothing is.
  String? unfilled(
    _Track now,
    int empty,
    Rect box, {
    Map<int, int>? knob,
    double at = 0,
    (Offset, double)? within,
  }) {
    bool isOpen(int x, int y) {
      final point = Offset(x + .5, y + .5);
      return !(knob != null && x + 1 > at && x < at + (knob[y] ?? 0)) &&
          (within == null || (point - within.$1).distance < within.$2 - 1) &&
          _at(x, y) != _page &&
          _alike(_at(x, y), empty) &&
          _alike(now._at(x, y), empty) &&
          !_isWord(x, y) &&
          !now._isWord(x, y);
    }

    final (left, right) = (box.left.ceil(), box.right.floor());
    final (top, bottom) = (box.top.ceil(), box.bottom.floor());
    for (var y = top; y < bottom; y++) {
      var run = 0;
      for (var x = left; x < right; x++) {
        run = isOpen(x, y) ? run + 1 : 0;
        if (run == 8) return '${x - 7} to ${x + 1} from the start, $y down';
      }
    }
    for (var x = left; x < right; x++) {
      var run = 0;
      for (var y = top; y < bottom; y++) {
        run = isOpen(x, y) ? run + 1 : 0;
        if (run == 8) return '$x from the start, ${y - 7} to ${y + 1} down';
      }
    }
    return null;
  }
}

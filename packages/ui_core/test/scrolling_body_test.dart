import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_core/ui_core.dart';

const double _least = 80;

Widget _field(
  String name, {
  TextEditingController? controller,
  FocusNode? focusNode,
}) => Column(
  key: ValueKey(name),
  crossAxisAlignment: CrossAxisAlignment.stretch,
  mainAxisSize: MainAxisSize.min,
  children: [
    Text(name),
    TextField(
      key: ValueKey('$name line'),
      controller: controller,
      focusNode: focusNode,
    ),
  ],
);

const Key _title = ValueKey('title');
const Key _save = ValueKey('save');

/// A dialog of [height] at most, on [RawScrollingBody] or, with [column], as
/// looks laid theirs out before it.
Widget _app({
  required double height,
  Widget? child,
  bool column = false,
  double scale = 1,
  TextDirection direction = TextDirection.ltr,
  double padding = 20,
  VoidCallback? onSave,
  bool intrinsic = false,
}) {
  const top = Padding(
    padding: EdgeInsets.only(bottom: 10),
    child: SizedBox(key: _title, height: 30, child: Text('Rename')),
  );
  final bottom = Padding(
    padding: const EdgeInsets.only(top: 10),
    child: SizedBox(
      key: _save,
      height: 40,
      child: TextButton(onPressed: onSave ?? () {}, child: const Text('Save')),
    ),
  );
  final middle = child ?? const SizedBox(height: 300, child: Placeholder());
  Widget body = column
      ? Padding(
          padding: EdgeInsets.all(padding),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              top,
              Flexible(child: SingleChildScrollView(child: middle)),
              bottom,
            ],
          ),
        )
      : RawScrollingBody(
          padding: EdgeInsets.all(padding),
          minChildHeight: _least,
          top: top,
          bottom: bottom,
          child: middle,
        );
  if (intrinsic) body = IntrinsicWidth(child: body);
  return MaterialApp(
    home: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(scale)),
        child: Directionality(
          textDirection: direction,
          child: Material(
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: 300, maxHeight: height),
                child: body,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

Rect _shown(WidgetTester tester) =>
    tester.getRect(find.byType(RawScrollingBody));

ScrollPosition _outer(WidgetTester tester) => tester
    .state<ScrollableState>(
      find
          .descendant(
            of: find.byType(RawScrollingBody),
            matching: find.byType(Scrollable),
          )
          .first,
    )
    .position;

ScrollPosition _inner(WidgetTester tester) => tester
    .state<ScrollableState>(
      find
          .descendant(
            of: find.byType(SingleChildScrollView),
            matching: find.byWidgetPredicate(
              (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
            ),
          )
          .first,
    )
    .position;

Widget _bounded(double height, Widget body) => MaterialApp(
  home: Material(
    child: Align(
      alignment: Alignment.topLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 300, maxHeight: height),
        child: body,
      ),
    ),
  ),
);

void main() {
  testWidgets('with room it is the column it stands for', (tester) async {
    for (final intrinsic in [false, true]) {
      for (final (height, held) in [
        (600.0, 120.0),
        (600.0, 900.0),
        (210.0, 900.0),
        (150.0, 20.0),
      ]) {
        final child = SizedBox(height: held, child: const Placeholder());
        final rects = <List<Rect>>[];
        for (final column in [true, false]) {
          await tester.pumpWidget(
            _app(
              height: height,
              child: child,
              column: column,
              intrinsic: intrinsic,
            ),
          );
          rects.add([
            for (final part in [
              find.byKey(_title),
              find.byKey(_save),
              find.byType(Placeholder),
            ])
              tester.getRect(part),
            // The body's reaches to its edges, the padding inside.
            EdgeInsets.symmetric(
              horizontal: column ? 0 : 20,
            ).deflateRect(tester.getRect(find.byType(SingleChildScrollView))),
          ]);
        }
        expect(rects[1], rects[0], reason: '$height, holding $held');
        expect(_outer(tester).maxScrollExtent, 0);
      }
    }
  });

  testWidgets('with less than the least, all of it scrolls', (tester) async {
    var saved = 0;
    await tester.pumpWidget(_app(height: 140, onSave: () => saved++));
    expect(tester.takeException(), isNull);
    expect(_shown(tester).height, 140);
    // 40 round it, 40 over, 50 under and the child's 300.
    expect(_outer(tester).maxScrollExtent, 40 + 40 + 50 + 300 - 140);
    expect(_inner(tester).maxScrollExtent, 0);

    // A finger on the title moves it, the title with it.
    final title = tester.getTopLeft(find.byKey(_title));
    await tester.drag(find.byKey(_title), const Offset(0, -60));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.byKey(_title)).dy, lessThan(title.dy - 20));

    await tester.dragUntilVisible(
      find.byKey(_save),
      find.byType(RawScrollingBody),
      const Offset(0, -80),
    );
    await tester.fling(
      find.byType(RawScrollingBody),
      const Offset(0, -400),
      2000,
    );
    await tester.pumpAndSettle();
    final save = tester.getRect(find.byKey(_save));
    expect(save.bottom, _shown(tester).bottom - 20);
    await tester.tap(find.text('Save'));
    expect(saved, 1);
  });

  testWidgets('what does not reach the least but fits stands', (tester) async {
    // 30 for the child, which is 30 tall.
    await tester.pumpWidget(
      _app(height: 160, child: const SizedBox(height: 30)),
    );
    expect(_outer(tester).maxScrollExtent, 0);
    expect(_shown(tester).height, 160);
    await tester.pumpWidget(
      _app(height: 160, child: const SizedBox(height: 31)),
    );
    expect(_outer(tester).maxScrollExtent, 1);
  });

  for (final direction in TextDirection.values) {
    for (final scale in [1.0, 2.0]) {
      testWidgets(
        'a field keeps its focus, its words and its caret and stays in view '
        'as the height goes and comes back, ${direction.name} at $scale',
        (tester) async {
          final text = TextEditingController(text: 'Milk and bread');
          final node = FocusNode();
          addTearDown(text.dispose);
          addTearDown(node.dispose);
          final fields = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _field('Name'),
              const SizedBox(height: 16),
              _field('Note', controller: text, focusNode: node),
              const SizedBox(height: 16),
              _field('Place'),
            ],
          );
          Widget at(double height) => _app(
            height: height,
            child: fields,
            scale: scale,
            direction: direction,
          );
          await tester.pumpWidget(at(560));
          node.requestFocus();
          await tester.pump();
          text.selection = const TextSelection.collapsed(offset: 4);
          await tester.pumpAndSettle();
          final state = tester.state(find.byKey(const ValueKey('Note line')));
          final element = tester.element(find.byKey(_title));

          // As a keyboard rises and goes: a few pixels a frame.
          final heights = [
            for (var h = 560.0; h >= 120; h -= 22) h,
            for (var h = 120.0; h <= 560; h += 22) h,
          ];
          var together = false;
          for (final height in heights) {
            await tester.pumpWidget(at(height));
            await tester.pump();
            expect(tester.takeException(), isNull);
            together |= _outer(tester).maxScrollExtent > 0;
            expect(node.hasFocus, isTrue, reason: 'at $height');
            expect(text.selection.extentOffset, 4);
            final line = tester.getRect(
              find.descendant(
                of: find.byKey(const ValueKey('Note line')),
                matching: find.byType(EditableText),
              ),
            );
            final shown = _shown(tester);
            expect(
              line.top,
              greaterThanOrEqualTo(shown.top - 0.01),
              reason: 'at $height',
            );
            expect(
              line.bottom,
              lessThanOrEqualTo(shown.bottom + 0.01),
              reason: 'at $height',
            );
          }
          expect(together, isTrue);
          expect(tester.state(find.byKey(const ValueKey('Note line'))), state);
          expect(tester.element(find.byKey(_title)), element);
          expect(tester.testTextInput.hasAnyClients, isTrue);
          expect(_outer(tester).maxScrollExtent, 0);
        },
      );
    }
  }

  testWidgets('what is in view stays where it is as they begin to scroll '
      'together and as they stop', (tester) async {
    const mark = ValueKey('mark');
    const child = Column(
      children: [
        SizedBox(height: 150),
        SizedBox(key: mark, height: 20, width: 20),
        SizedBox(height: 400),
      ],
    );
    // 130 round the child: 80 for it at 210.
    await tester.pumpWidget(_app(height: 212, child: child));
    _inner(tester).jumpTo(100);
    await tester.pump();
    final before = tester.getTopLeft(find.byKey(mark));

    await tester.pumpWidget(_app(height: 208, child: child));
    expect(_outer(tester).maxScrollExtent, greaterThan(0));
    expect(tester.getTopLeft(find.byKey(mark)), before);
    expect(_outer(tester).pixels, 100);
    expect(_inner(tester).pixels, 0);

    await tester.pumpWidget(_app(height: 212, child: child));
    expect(tester.getTopLeft(find.byKey(mark)), before);
    expect(_outer(tester).pixels, 0);
    expect(_inner(tester).pixels, 100);
  });

  testWidgets('Tab brings a button into view', (tester) async {
    await tester.pumpWidget(_app(height: 140));
    final button = find.text('Save');
    expect(tester.getRect(button).top, greaterThan(_shown(tester).bottom));
    Focus.of(tester.element(button)).requestFocus();
    await tester.pump();
    FocusManager.instance.primaryFocus!.previousFocus();
    FocusManager.instance.primaryFocus!.nextFocus();
    await tester.pumpAndSettle();
    expect(
      tester.getRect(find.byKey(_save)).bottom,
      lessThanOrEqualTo(_shown(tester).bottom),
    );
  });

  testWidgets('expand takes the height it is given', (tester) async {
    for (final column in [true, false]) {
      await tester.pumpWidget(
        MaterialApp(
          home: Align(
            alignment: Alignment.topCenter,
            child: SizedBox(
              width: 300,
              height: 400,
              child: column
                  ? const Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SizedBox(key: _title, height: 30),
                        Expanded(
                          child: SingleChildScrollView(
                            child: SizedBox(height: 50),
                          ),
                        ),
                        SizedBox(key: _save, height: 40),
                      ],
                    )
                  : const RawScrollingBody(
                      expand: true,
                      minChildHeight: _least,
                      top: SizedBox(key: _title, height: 30),
                      bottom: SizedBox(key: _save, height: 40),
                      child: SizedBox(height: 50),
                    ),
            ),
          ),
        ),
      );
      expect(tester.getRect(find.byKey(_save)).bottom, 400);
      expect(
        tester.getSize(find.byType(SingleChildScrollView)),
        const Size(300, 330),
      );
    }
  });

  testWidgets('in a bottom sheet a drag scrolls all of it, and at the top '
      'takes the sheet', (tester) async {
    tester.view
      ..physicalSize = const Size(400, 300)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.of(context).push(
              RawBottomSheetRoute<void>(
                builder: (context, details) => Material(
                  child: RawScrollingBody(
                    controller: details.scrollController,
                    minChildHeight: 200,
                    top: const SizedBox(key: _title, height: 60),
                    bottom: const SizedBox(key: _save, height: 60),
                    child: const SizedBox(height: 300),
                  ),
                ),
              ),
            ),
            child: const Text('Open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    final body = find.byType(RawScrollingBody);
    final top = tester.getTopLeft(body).dy;
    expect(_outer(tester).maxScrollExtent, greaterThan(0));

    await tester.drag(body, const Offset(0, -500));
    await tester.pumpAndSettle();
    expect(tester.getRect(find.byKey(_save)).bottom, 300);
    expect(tester.getTopLeft(body).dy, top);

    _outer(tester).jumpTo(0);
    await tester.pump();
    await tester.fling(body, const Offset(0, 250), 3000);
    await tester.pumpAndSettle();
    expect(body, findsNothing);
  });

  testWidgets('a screen reader reaches what is scrolled off', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_app(height: 140));
    expect(find.semantics.byLabel('Save'), findsOne);
    tester.semantics.showOnScreen(find.semantics.byLabel('Save'));
    await tester.pumpAndSettle();
    expect(
      tester.getRect(find.text('Save')).bottom,
      lessThanOrEqualTo(_shown(tester).bottom),
    );
    handle.dispose();
  });

  testWidgets('a controller given has the child alone', (tester) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    Widget at(double height) => MaterialApp(
      home: Align(
        alignment: Alignment.topCenter,
        child: SizedBox(
          width: 300,
          height: height,
          child: RawScrollingBody(
            controller: controller,
            minChildHeight: _least,
            top: const SizedBox(height: 40),
            child: const SizedBox(height: 300),
          ),
        ),
      ),
    );
    await tester.pumpWidget(at(200));
    controller.jumpTo(30);
    expect(controller.offset, 30);
    expect(_outer(tester).maxScrollExtent, 0);
    await tester.pumpWidget(at(100));
    expect(controller.offset, 0);
    expect(_outer(tester).pixels, 30);
  });

  testWidgets('one scrollbar shows, of what scrolls', (tester) async {
    Future<int> thumbs(double height, Widget child) async {
      await tester.pumpWidget(
        MaterialApp(
          home: ScrollConfiguration(
            behavior: const _Bars(),
            child: Align(
              alignment: Alignment.topCenter,
              child: SizedBox(width: 300, height: height, child: child),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return tester.allRenderObjects
          .whereType<RenderCustomPaint>()
          .map((box) => box.foregroundPainter)
          .whereType<ScrollbarPainter>()
          .where((bar) {
            final canvas = TestRecordingCanvas();
            bar.paint(canvas, const Size(300, 300));
            return canvas.invocations.isNotEmpty;
          })
          .length;
    }

    Widget body(double held) => RawScrollingBody(
      minChildHeight: _least,
      top: const SizedBox(height: 40),
      child: SizedBox(height: held),
    );
    // The child alone, all of it, and nothing.
    expect(await thumbs(200, body(400)), 1);
    expect(_outer(tester).maxScrollExtent, 0);
    expect(await thumbs(100, body(400)), 1);
    expect(_outer(tester).maxScrollExtent, greaterThan(0));
    expect(await thumbs(200, body(90)), 0);
    // Scrolling the child tells the outer one's bar nothing.
    await thumbs(200, body(400));
    _inner(tester).jumpTo(50);
    await tester.pumpAndSettle();
    expect(await thumbs(200, body(400)), 1);
  });

  testWidgets('a mouse wheel scrolls it', (tester) async {
    await tester.pumpWidget(_app(height: 140));
    final pointer = TestPointer(1, PointerDeviceKind.mouse);
    pointer.hover(_shown(tester).center);
    await tester.sendEventToBinding(pointer.scroll(const Offset(0, 50)));
    await tester.pump();
    expect(_outer(tester).pixels, 50);
  });

  testWidgets('a child with a list of its own is given the height left', (
    tester,
  ) async {
    Widget app(double height) => _bounded(
      height,
      RawScrollingBody(
        minChildHeight: _least,
        childMayScroll: true,
        top: const SizedBox(key: _title, height: 30),
        bottom: const SizedBox(key: _save, height: 40),
        child: ListView(
          children: [
            for (var i = 0; i < 30; i++)
              SizedBox(height: 20, child: Text('Row $i')),
          ],
        ),
      ),
    );
    await tester.pumpWidget(app(270));
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(ListView)).height, 200);
    expect(_outer(tester).maxScrollExtent, 0);

    await tester.pumpWidget(app(100));
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(ListView)).height, _least);
    expect(_outer(tester).maxScrollExtent, 30 + 40 + _least - 100);
  });

  testWidgets('a list dragged while all three scroll comes whole into view', (
    tester,
  ) async {
    await tester.pumpWidget(
      _bounded(
        100,
        RawScrollingBody(
          minChildHeight: _least,
          childMayScroll: true,
          top: const SizedBox(key: _title, height: 30),
          bottom: const SizedBox(key: _save, height: 40),
          child: ListView(
            children: [
              for (var i = 0; i < 30; i++)
                SizedBox(height: 20, child: Text('Row $i')),
            ],
          ),
        ),
      ),
    );
    expect(tester.getRect(find.byType(ListView)).bottom, greaterThan(100));
    await tester.drag(find.text('Row 1'), const Offset(0, -1000));
    await tester.pumpAndSettle();
    final shown = _shown(tester);
    expect(tester.getRect(find.byType(ListView)).bottom, shown.bottom);
    await tester.drag(find.byType(ListView), const Offset(0, -1000));
    await tester.pumpAndSettle();
    expect(tester.getRect(find.text('Row 29')).bottom, shown.bottom);
  });

  testWidgets('a column that would run off the height left scrolls', (
    tester,
  ) async {
    await tester.pumpWidget(
      _bounded(
        200,
        RawScrollingBody(
          minChildHeight: _least,
          childMayScroll: true,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < 10; i++)
                SizedBox(width: 120, height: 50, child: Text('Row $i')),
            ],
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    // With nothing over or under it, as wide as it is.
    expect(_shown(tester).size, const Size(120, 200));
    expect(_inner(tester).maxScrollExtent, 10 * 50 - 200);
  });

  testWidgets('a child whose fixed boxes change with the height', (
    tester,
  ) async {
    // A box of a fixed size is laid out by itself, after the body: its new
    // text is not measured, its new row has no size, as the body lays out.
    Widget app(double height, {required bool changed}) => _bounded(
      height,
      RawScrollingBody(
        minChildHeight: _least,
        childMayScroll: true,
        top: const SizedBox(key: _title, height: 30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox.square(
              dimension: 40,
              child: Center(child: Text(changed ? '24' : '2')),
            ),
            SizedBox(
              width: 80,
              height: 60,
              child: Column(
                children: [const Text('Mon'), if (changed) const Text('Tue')],
              ),
            ),
          ],
        ),
      ),
    );
    await tester.pumpWidget(app(300, changed: false));
    await tester.pumpWidget(app(120, changed: true));
    expect(tester.takeException(), isNull);
    expect(find.text('24'), findsOneWidget);
    await tester.pumpWidget(app(300, changed: false));
    expect(tester.takeException(), isNull);
  });

  testWidgets('words cut at the height left scroll', (tester) async {
    final words = List.filled(60, 'word').join(' ');
    await tester.pumpWidget(
      _bounded(
        200,
        RawScrollingBody(
          minChildHeight: _least,
          childMayScroll: true,
          child: SizedBox(width: 120, child: Text(words)),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    final whole = tester.getSize(find.text(words)).height;
    expect(whole, greaterThan(200));
    expect(_inner(tester).maxScrollExtent, whole - 200);
  });

  testWidgets('rows of the child are shown whole', (tester) async {
    Widget app(double height) => _bounded(
      height,
      const RawScrollingBody(
        minChildHeight: _least,
        childRowHeight: 18,
        bottom: SizedBox(key: _save, height: 41),
        child: SizedBox(height: 18.0 * 20, child: Placeholder()),
      ),
    );
    await tester.pumpWidget(app(200));
    // 159 left: eight rows.
    expect(tester.getSize(find.byType(SingleChildScrollView)).height, 144);
    expect(_shown(tester).height, 144 + 41);

    await tester.pumpWidget(app(100));
    expect(_shown(tester).height, 100);
    expect(_outer(tester).maxScrollExtent, 18 * 20 + 41 - 100);

    await tester.pumpWidget(app(600));
    expect(_shown(tester).height, 18 * 20 + 41);
  });

  testWidgets('the actions of a dialog scroll where a field would not fit', (
    tester,
  ) async {
    Widget app(double least) => _bounded(
      150,
      RawAlertDialog(
        title: 'Rename',
        minContentHeight: least,
        content: const SizedBox(height: 120, child: Placeholder()),
        actions: [RawDialogAction(label: 'Save', onPressed: () {})],
        actionBuilder: (context, action, states) =>
            SizedBox(key: _save, height: 60, child: Text(action.label)),
      ),
    );
    await tester.pumpWidget(app(0));
    expect(tester.getRect(find.byKey(_save)).bottom, lessThanOrEqualTo(150));

    await tester.pumpWidget(app(100));
    expect(tester.getRect(find.byKey(_save)).bottom, greaterThan(150));
    await tester.drag(find.byType(Placeholder), const Offset(0, -200));
    await tester.pumpAndSettle();
    expect(tester.getRect(find.byKey(_save)).bottom, lessThanOrEqualTo(150));
  });
}

class _Bars extends ScrollBehavior {
  const _Bars();

  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => RawScrollbar(
    controller: details.controller,
    thumbVisibility: true,
    child: child,
  );
}

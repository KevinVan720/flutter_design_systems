import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

void main() {
  const body = Key('body');

  // Until nothing moves; one that never came to rest is told within ten seconds.
  Future<int> rest(WidgetTester t) => t.pumpAndSettle(
    const Duration(milliseconds: 50),
    EnginePhase.sendSemanticsUpdate,
    const Duration(seconds: 10),
  );

  // Opens one from a page and tells what it was closed with, once it is.
  Future<List<Object?>> open(
    WidgetTester t, {
    bool dismissible = true,
    bool still = false,
  }) async {
    await ready(t, size: const Size(440, 600));
    final told = <Object?>[];
    await t.pumpWidget(
      MediaQuery(
        data: MediaQueryData(
          size: const Size(440, 600),
          disableAnimations: still,
        ),
        child: GlassApp(
          debugShowCheckedModeBanner: false,
          home: Builder(
            builder: (context) => Center(
              child: GlassButton(
                onPressed: () async => told.add(
                  await showGlassSheet<String>(
                    context,
                    dismissible: dismissible,
                    semanticLabel: 'Colour',
                    builder: (context) => SizedBox(
                      key: body,
                      height: 300,
                      child: Center(
                        child: GlassButton(
                          onPressed: () => Navigator.pop(context, 'Red'),
                          child: const Text('Red'),
                        ),
                      ),
                    ),
                  ),
                ),
                child: const Text('Choose'),
              ),
            ),
          ),
        ),
      ),
    );
    await rest(t);
    await t.tap(find.text('Choose'));
    await rest(t);
    expect(find.byKey(body), findsOneWidget);
    expect(told, isEmpty);
    return told;
  }

  testWidgets('hands back what it was closed with', (t) async {
    final told = await open(t);
    await t.tap(find.text('Red'));
    await t.pump();
    expect(told, ['Red'], reason: 'as it starts to go');
    await rest(t);
    expect(find.byKey(body), findsNothing);
    expect(find.text('Choose'), findsOneWidget);
  });

  for (final (name, close) in <(String, Future<void> Function(WidgetTester))>[
    ('a tap beside it', (t) => t.tapAt(const Offset(220, 60))),
    ('Escape', (t) => t.sendKeyEvent(LogicalKeyboardKey.escape)),
    ("the system's back", (t) => t.binding.handlePopRoute()),
    ('a pull', (t) => t.fling(find.byKey(body), const Offset(0, 300), 1500)),
  ]) {
    testWidgets('$name closes it with null, and only it', (t) async {
      final told = await open(t);
      await close(t);
      await rest(t);
      expect(told, [null]);
      expect(find.byKey(body), findsNothing);
      expect(find.text('Choose'), findsOneWidget);
    });

    testWidgets('$name leaves one that is not dismissible', (t) async {
      final told = await open(t, dismissible: false);
      await close(t);
      await rest(t);
      expect(told, isEmpty);
      expect(find.byKey(body), findsOneWidget);
    });
  }

  testWidgets('it has left the page when its route goes', (t) async {
    final told = await open(t);
    await t.tap(find.text('Red'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 495));
    final low = find.byKey(body).evaluate().isEmpty
        ? 600.0
        : t.getRect(find.byKey(body)).top;
    expect(low, greaterThan(595));
    await rest(t);
    expect(told, ['Red']);
  });
}

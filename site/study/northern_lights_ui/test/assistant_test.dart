import 'package:flutter_test/flutter_test.dart';
import 'package:northern_lights_ui/northern_lights_ui.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_northern_lights/stint_northern_lights.dart';

void main() {
  const w = StintWords();

  // The light of what works never settles: time goes on in steps.
  Future<void> pass(WidgetTester tester, int milliseconds) async {
    await tester.pump();
    for (var gone = 0; gone < milliseconds; gone += 50) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  Future<void> launch(
    WidgetTester tester, {
    required double width,
    Place place = Place.assistant,
    StintLanguage language = StintLanguage.en,
    double scale = 1,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = Size(width, 900);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      StintNorthernLights(
        launch: StintLaunch.fromUri(
          Uri(
            queryParameters: {
              'page': place.name,
              'lang': language.name,
              'scale': '$scale',
            },
          ),
        ),
        repository: StintRepository(clock: () => studyMorning),
      ),
    );
    await pass(tester, 700);
  }

  Finder offer(AssistantThing thing) =>
      find.byKey(ValueKey('assistant-${thing.name}'));

  Finder icon(String label) => find.byWidgetPredicate(
    (v) => v is AuroraIconButton && v.semanticLabel == label,
  );

  Finder fieldButton(String label) => find.byWidgetPredicate(
    (v) => v is AuroraFieldButton && v.semanticLabel == label,
  );

  // Asks for [thing] and waits for the whole answer.
  Future<void> ask(WidgetTester tester, StintWords w, Finder what) async {
    await tester.ensureVisible(what);
    await pass(tester, 300);
    await tester.tap(what);
    await pass(tester, 400);
    expect(fieldButton(w.stopTimer), findsOneWidget);
    for (var i = 0; i < 60; i++) {
      if (fieldButton(w.stopTimer).evaluate().isEmpty) break;
      await pass(tester, 500);
    }
    await pass(tester, 1500);
    expect(fieldButton(w.speak), findsOneWidget);
  }

  for (final language in StintLanguage.values) {
    for (final (width, scale) in [(360.0, 2.0), (1440.0, 1.0)]) {
      testWidgets('every answer fits at $width, ${language.name}, ${scale}x', (
        tester,
      ) async {
        await launch(tester, width: width, language: language, scale: scale);
        for (final thing in AssistantThing.values) {
          await ask(tester, StintWords(language), offer(thing));
          expect(tester.takeException(), isNull, reason: thing.name);
        }
        await tester.pumpWidget(const SizedBox());
      });
    }
  }

  testWidgets('a new chat takes the talk away, and its button with it', (
    tester,
  ) async {
    await launch(tester, width: 1440);
    expect(icon(w.newChat), findsNothing);
    await ask(tester, w, offer(AssistantThing.week));
    expect(find.byType(AuroraChatBubble), findsOneWidget);
    await tester.tap(icon(w.newChat));
    await pass(tester, 700);
    expect(find.byType(AuroraChatBubble), findsNothing);
    expect(find.text(w.assistantGreeting), findsOneWidget);
    expect(icon(w.newChat), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the button in the field sends, stops, and speaks', (
    tester,
  ) async {
    await launch(tester, width: 402);
    expect(fieldButton(w.speak), findsOneWidget);
    await tester.enterText(find.byType(EditableText), 'Where is my week?');
    await pass(tester, 300);
    await tester.tap(fieldButton(w.send));
    await pass(tester, 300);
    expect(
      tester.widget<EditableText>(find.byType(EditableText)).controller.text,
      isEmpty,
    );
    expect(find.text('Where is my week?'), findsOneWidget);
    await tester.tap(fieldButton(w.stopTimer));
    await pass(tester, 500);
    expect(find.text(w.stopped), findsOneWidget);
    expect(fieldButton(w.speak), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a button stands on the last line of what is written', (
    tester,
  ) async {
    await launch(tester, width: 402);
    double fromFoot() =>
        tester.getRect(find.byType(AuroraTextField)).bottom -
        tester.getRect(find.byType(AuroraFieldButton)).bottom;
    final rest = fromFoot();
    final height = tester.getSize(find.byType(AuroraTextField)).height;
    await tester.enterText(find.byType(EditableText), 'One\ntwo\nthree');
    await pass(tester, 300);
    expect(
      tester.getSize(find.byType(AuroraTextField)).height,
      greaterThan(height + 40),
    );
    expect(fromFoot(), rest);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('on a phone Settings opens from Today, and goes back there', (
    tester,
  ) async {
    await launch(tester, width: 402, place: Place.today);
    await tester.tap(icon(w.settings));
    await pass(tester, 700);
    expect(find.text(w.aboutDetail), findsOneWidget);
    await tester.binding.handlePopRoute();
    await pass(tester, 700);
    expect(find.text(w.todaysPlan), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}

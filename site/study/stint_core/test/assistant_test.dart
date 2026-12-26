import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';
import 'package:ui_core/ui_core.dart' show RawLineChange, RawWorkState;

void main() {
  test('a link to a page the edition has not opens Today', () {
    final repository = StintRepository(latency: Duration.zero);
    final launch = StintLaunch.fromUri(Uri.parse('?page=assistant'));
    for (final (places, place) in [
      (Place.values, Place.assistant),
      (Place.withoutAssistant, Place.today),
    ]) {
      final c = StintController(repository, launch: launch, places: places);
      addTearDown(c.dispose);
      expect(c.place, place);
    }
  });

  late StintController c;

  Future<StintAssistant> open(
    WidgetTester tester, {
    StintLanguage language = StintLanguage.en,
    bool empty = false,
  }) async {
    c = StintController(
      StintRepository(clock: () => studyMorning, empty: empty),
      launch: StintLaunch(language: language),
    );
    addTearDown(c.dispose);
    final refreshed = c.refresh();
    await tester.pump(const Duration(seconds: 1));
    await refreshed;
    return c.assistant;
  }

  /// Lets the talk run to its end.
  Future<void> run(WidgetTester tester) =>
      tester.pump(const Duration(minutes: 1));

  AssistantCard cardOf(StintAssistant talk) =>
      (talk.entries.last as AssistantAnswer).card!;
  String wordsOf(StintAssistant talk) => [
    for (final text in (talk.entries.last as AssistantAnswer).paragraphs)
      text(talk.words),
  ].join(' ');
  void press(StintAssistant talk, String label) =>
      cardOf(talk).buttons
          .firstWhere((b) => b.label(talk.words) == label)
          .onPressed();
  Task task(String id) => c.data.tasks.firstWhere((t) => t.id == id);

  for (final language in StintLanguage.values) {
    group(language.name, () {
      testWidgets('the week: its figures are the timesheet\'s', (tester) async {
        final talk = await open(tester, language: language);
        final w = talk.words;
        final monday = mondayOf(studyToday);
        talk.pick(AssistantThing.week);
        expect(talk.busy, isTrue);
        await run(tester);
        expect(talk.busy, isFalse);
        final [said, work, answer] = talk.entries;
        expect(
          (said as AssistantSaid).text(w),
          talk.askFor(AssistantThing.week, w),
        );
        expect((work as AssistantWork).state, RawWorkState.done);
        expect(work.title(w), w.lookedAtEntries(c.entriesFor(monday).length));
        expect((answer as AssistantAnswer).done, isTrue);
        expect(wordsOf(talk), contains(w.duration(c.totalMinutes(monday))));
        final card = cardOf(talk);
        expect([
          for (final bar in card.bars) (bar.value * 60).round(),
        ], c.dailyMinutes(monday));
        expect(card.figures.first.value, c.totalMinutes(monday));
        press(talk, w.openTheReport);
        expect((c.place, c.timeView), (Place.time, TimeView.report));
        expect(answer.copyOf(w), contains(w.weekTotal));
      });

      testWidgets('Monday: added, the tasks are due then; Undo takes it back', (
        tester,
      ) async {
        final talk = await open(tester, language: language);
        final w = talk.words;
        final monday = addDays(mondayOf(studyToday), 7);
        talk.pick(AssistantThing.monday);
        await run(tester);
        final card = cardOf(talk);
        final all = [for (final row in card.rows) row.id];
        expect(all, hasLength(4));
        expect(all, isNot(contains(c.data.timer?.taskId)));
        final before = [for (final id in all) task(id)];
        final left = card.rows[1];
        card.onRemove!(left);
        final ids = [for (final row in card.rows) row.id];
        press(talk, w.addToMonday);
        expect(card.outcome!.text(w), w.blocksAdded(3));
        var last = 0;
        for (final id in ids) {
          final now = task(id);
          expect((now.due, now.reminder), (monday, true));
          expect(now.reminderMinute, greaterThan(last));
          expect(
            now.reminderMinute + now.estimate <= 12 * 60 ||
                now.reminderMinute >= 13 * 60,
            isTrue,
            reason: 'lunch is free',
          );
          last = now.reminderMinute;
        }
        final out = before.firstWhere((t) => t.id == left.id);
        expect(
          (task(left.id).due, task(left.id).reminder),
          (out.due, out.reminder),
          reason: 'it was taken out',
        );
        card.outcome!.onAction();
        expect(card.outcome, isNull);
        for (final was in before) {
          final now = task(was.id);
          expect(
            (now.due, now.reminder, now.reminderMinute),
            (was.due, was.reminder, was.reminderMinute),
          );
        }
      });

      testWidgets('the brief: kept, the project has the new one', (
        tester,
      ) async {
        final talk = await open(tester, language: language);
        final w = talk.words;
        final before = c.briefOf('workshops');
        talk.pick(AssistantThing.brief);
        await run(tester);
        final lines = cardOf(talk).lines(w);
        int count(RawLineChange change) =>
            lines.where((l) => l.change == change).length;
        expect(count(RawLineChange.removed), 2);
        expect(count(RawLineChange.added), 2);
        press(talk, w.undo);
        expect(c.briefOf('workshops'), before);
        cardOf(talk).outcome!.onAction();
        press(talk, w.keep);
        final after = c.briefOf('workshops');
        expect(w.lengthOf(after), lessThan(w.lengthOf(before)));
        expect(wordsOf(talk), contains(w.number(w.lengthOf(after))));
        // Asked again, there is nothing left to shorten.
        talk.pick(AssistantThing.brief);
        await run(tester);
        expect((talk.entries.last as AssistantAnswer).card, isNull);
        expect(wordsOf(talk), w.alreadyShort(w.lengthOf(after)));
      });

      testWidgets('the signs: email fails, and a comment stands on the task', (
        tester,
      ) async {
        final talk = await open(tester, language: language);
        final w = talk.words;
        talk.pick(AssistantThing.reminder);
        await run(tester);
        final work = talk.entries[1] as AssistantWork;
        expect(work.state, RawWorkState.failed);
        expect(work.title(w), w.emailNotConnected);
        final card = cardOf(talk);
        expect(card.state, RawWorkState.needsYou);
        expect(card.buttons, hasLength(3));
        final comments = c.data.comments.length;
        press(talk, w.byComment);
        await tester.pump(const Duration(seconds: 1));
        expect(c.data.comments, hasLength(comments + 1));
        card.outcome!.onAction();
        expect((c.draft?.task.id, c.taskView), ('ST-107', TaskView.comments));
      });

      testWidgets('nothing in the app: a sentence each, and no card', (
        tester,
      ) async {
        final talk = await open(tester, language: language, empty: true);
        for (final thing in AssistantThing.values) {
          talk.pick(thing);
          await run(tester);
          expect(talk.busy, isFalse, reason: thing.name);
          final answer = talk.entries.last as AssistantAnswer;
          expect(answer.done, isTrue, reason: thing.name);
          expect(answer.card, isNull, reason: thing.name);
        }
      });
    });
  }

  testWidgets('a reminder is turned on, or nothing is done', (tester) async {
    final talk = await open(tester);
    // Read before anything is said: it is the talk itself, not a copy.
    expect(talk.entries, isEmpty);
    final w = talk.words;
    talk.pick(AssistantThing.reminder);
    await run(tester);
    press(talk, w.notNow);
    expect(task('ST-107').reminder, isFalse);
    cardOf(talk).outcome!.onAction();
    press(talk, w.byReminder);
    expect(task('ST-107').reminder, isTrue);
  });

  testWidgets('stopped at any moment it holds, and goes on to the same end', (
    tester,
  ) async {
    final talk = await open(tester);
    for (final thing in AssistantThing.values) {
      talk
        ..newChat()
        ..pick(thing);
      await run(tester);
      final whole = (talk.entries.last as AssistantAnswer).copyOf(talk.words);
      talk
        ..newChat()
        ..pick(thing);
      var stops = 0;
      while (talk.busy) {
        // Longer than any one step, which begins again when it goes on.
        await tester.pump(const Duration(milliseconds: 1400));
        if (!talk.busy) break;
        talk.stop();
        stops++;
        final answer = talk.entries.last;
        final come = answer is AssistantAnswer ? answer.come : 0;
        final rows = talk.entries.length;
        await run(tester);
        expect(
          (talk.busy, talk.paused, talk.entries.length),
          (true, true, rows),
        );
        if (answer is AssistantAnswer) expect(answer.come, come);
        talk.goOn();
      }
      expect(stops, greaterThan(1));
      expect((talk.entries.last as AssistantAnswer).copyOf(talk.words), whole);
    }
  });

  testWidgets('another question leaves the answer under way', (tester) async {
    final talk = await open(tester);
    talk.pick(AssistantThing.week);
    await tester.pump(const Duration(milliseconds: 1300));
    talk
      ..stop()
      ..pick(AssistantThing.monday);
    expect((talk.busy, talk.paused), (true, false));
    expect((talk.entries[1] as AssistantWork).state, RawWorkState.paused);
    await run(tester);
    expect(
      [for (final e in talk.entries) e.runtimeType],
      [
        AssistantSaid,
        AssistantWork,
        AssistantSaid,
        AssistantWork,
        AssistantAnswer,
      ],
    );
    expect(cardOf(talk).rows, hasLength(4));
  });

  testWidgets('its own words in any language are known; others are not', (
    tester,
  ) async {
    final talk = await open(tester);
    for (final language in StintLanguage.values) {
      talk
        ..newChat()
        ..send(' ${talk.askFor(AssistantThing.monday, StintWords(language))}');
      await run(tester);
      expect(cardOf(talk).rows, isNotEmpty, reason: language.name);
    }
    talk
      ..newChat()
      ..send('   ');
    expect(talk.entries, isEmpty);
    talk.send('Write me a poem');
    await run(tester);
    expect(wordsOf(talk), talk.words.onlyTheseFour);
    expect(talk.offers, AssistantThing.values);
    // Asked, a thing leaves the offers.
    talk.pick(AssistantThing.week);
    expect(talk.offers, isEmpty);
    await run(tester);
    expect(talk.offers, isNot(contains(AssistantThing.week)));
    talk.newChat();
    expect(talk.offers, AssistantThing.values);
  });

  testWidgets('a spoken message sends itself, or is dropped', (tester) async {
    final talk = await open(tester);
    talk.speak();
    await tester.pump(const Duration(seconds: 1));
    expect(talk.dictation!.length, const Duration(seconds: 1));
    talk.cancelSpeech();
    expect(talk.dictation, isNull);
    expect(talk.entries, isEmpty);
    talk.speak();
    await tester.pump(const Duration(seconds: 5));
    expect(talk.dictation, isNull);
    final said = talk.entries.first as AssistantSaid;
    expect(said.voice!.length, greaterThan(const Duration(seconds: 3)));
    expect(said.text(talk.words), talk.askFor(AssistantThing.week, talk.words));
    await run(tester);
    expect(cardOf(talk).bars, hasLength(7));
  });

  testWidgets('a screen reader hears the start and the end', (tester) async {
    final talk = await open(tester);
    final heard = <String>[];
    talk
      ..announce = heard.add
      ..pick(AssistantThing.reminder);
    await run(tester);
    final w = talk.words;
    expect(heard, [w.answerStarted, w.answerNeeded]);
    press(talk, w.notNow);
    expect(heard.last, w.notReminded);
  });

  test('a brief and its shorter one say the same, line for line', () {
    for (final language in StintLanguage.values) {
      final w = StintWords(language);
      final plan = seedPlans().firstWhere((p) => p.project == 'workshops');
      final was = w.text(plan.brief).split('\n');
      final now = w.text(shorterWorkshopBrief).split('\n');
      expect(now, hasLength(was.length), reason: language.name);
      for (final plan in seedPlans()) {
        expect(w.text(plan.brief), isNotEmpty, reason: plan.project);
      }
    }
  });
}

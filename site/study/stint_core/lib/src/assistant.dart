import 'dart:async';
import 'dart:collection' show UnmodifiableListView;
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show TextEditingController;
import 'package:ui_core/ui_core.dart'
    show RawCodeLine, RawLineChange, RawWorkState;

import 'assistant_words.dart';
import 'controller.dart';
import 'fixtures.dart';
import 'models.dart';
import 'words.dart';

/// Words that follow the app's language, also in a talk that stands already.
typedef AssistantText = String Function(StintWords w);

/// One row of the talk. Each tells its own changes.
sealed class AssistantEntry extends ChangeNotifier {
  AssistantEntry(this.id);
  final int id;
  bool _gone = false;

  void _tell() {
    if (!_gone) notifyListeners();
  }

  @override
  void dispose() {
    _gone = true;
    super.dispose();
  }
}

/// What the person asked for, typed, picked or spoken.
class AssistantSaid extends AssistantEntry {
  AssistantSaid(super.id, this.text, {this.voice});
  final AssistantText text;

  /// Its sound, when it was spoken.
  final AssistantVoice? voice;
}

/// A spoken message: how loud it was, ten times a second.
class AssistantVoice {
  const AssistantVoice(this.levels);
  final List<double> levels;
  Duration get length => Duration(milliseconds: 100 * levels.length);
}

/// Work on the way to an answer: one line that opens to its steps.
class AssistantWork extends AssistantEntry {
  AssistantWork(super.id, this.title);
  AssistantText title;
  RawWorkState state = RawWorkState.working;
  final List<(AssistantText, RawWorkState)> steps = [];
}

/// An answer: its paragraphs as they are written, and the card under them.
class AssistantAnswer extends AssistantEntry {
  AssistantAnswer(super.id, this.paragraphs, {this.card});
  final List<AssistantText> paragraphs;
  final AssistantCard? card;

  /// How many letters of the paragraphs have come.
  int come = 0;

  /// Whether every word is there, and the card comes.
  bool done = false;

  /// Whether the card, too, is there.
  bool whole = false;

  /// Whether it was left half written, for another question.
  bool left = false;

  /// What a copy holds: the words, then the card's.
  String copyOf(StintWords w) => [
    for (final text in paragraphs) text(w),
    if (card case final card?) card.copyOf(w),
  ].join('\n\n');
}

/// A bar of a card: its name under it, in a narrow place its [short] one, its
/// value as it is read aloud, and whether it is today's.
typedef AssistantBar = ({
  AssistantText label,
  AssistantText short,
  AssistantText spoken,
  double value,
  bool now,
});

/// A figure of a card, which rolls to its [value].
typedef AssistantFigure = ({
  AssistantText label,
  int value,
  String Function(StintWords w, int value) format,
});

/// A row of a card.
typedef AssistantRow = ({
  String id,
  AssistantText lead,
  AssistantText title,
  AssistantText note,
});

/// What a card can be answered with.
typedef AssistantButton = ({
  AssistantText label,
  VoidCallback onPressed,
  bool main,
});

/// The line a card folds into once it is answered, and what it still offers.
/// Without a [state] nothing was done, and it has no mark.
typedef AssistantOutcome = ({
  RawWorkState? state,
  AssistantText text,
  AssistantText action,
  VoidCallback onAction,
});

/// A card of an answer, as data: a look draws what it holds, in this order.
class AssistantCard extends ChangeNotifier {
  AssistantCard({
    required this.title,
    this.state,
    this.bars = const [],
    this.figures = const [],
    this.rows = const [],
    this.lines = _none,
  }) : _all = rows;

  final AssistantText title;

  /// The mark before its title; null: none.
  final RawWorkState? state;
  final List<AssistantBar> bars;
  final List<AssistantFigure> figures;
  List<AssistantRow> rows;

  // Its rows before any was taken out.
  final List<AssistantRow> _all;

  /// A change to review, line by line.
  final List<RawCodeLine> Function(StintWords w) lines;

  /// Takes a row out; null: the rows stay.
  void Function(AssistantRow row)? onRemove;
  List<AssistantButton> buttons = const [];

  /// Null while the card stands open.
  AssistantOutcome? outcome;
  bool _gone = false;

  static List<RawCodeLine> _none(StintWords w) => const [];

  void _change(VoidCallback change) {
    change();
    if (!_gone) notifyListeners();
  }

  void _open() => _change(() {
    if (rows.isEmpty) rows = _all;
    outcome = null;
  });

  /// What it holds as plain text.
  String copyOf(StintWords w) => [
    if (outcome case final outcome?)
      outcome.text(w)
    else ...[
      title(w),
      for (final bar in bars) bar.spoken(w),
      for (final f in figures) '${f.label(w)}: ${f.format(w, f.value)}',
      for (final row in rows) '${row.lead(w)} ${row.title(w)}',
      if (lines(w) case final lines when lines.isNotEmpty)
        RawCodeLine.textOf(lines),
    ],
  ].join('\n');

  @override
  void dispose() {
    _gone = true;
    super.dispose();
  }
}

/// A message being spoken. Nothing is recorded: the words are one of the
/// four things, and the level is made up.
class AssistantDictation extends ChangeNotifier {
  AssistantDictation._(this._talk, this.thing) {
    _clock = Timer.periodic(const Duration(milliseconds: 100), _tick);
  }

  final StintAssistant _talk;
  final AssistantThing thing;
  late final Timer _clock;
  final List<double> _levels = [];

  /// How loud it is now, 0 to 1.
  double get level => _levels.lastOrNull ?? 0;
  Duration get length => Duration(milliseconds: 100 * _levels.length);

  /// How much of the words has been said, 0 to 1.
  double get share => ((_levels.length - _before) / _speaking).clamp(0, 1);

  // Tenths of a second before the first word, for the words, and after them.
  static const _before = 5, _speaking = 26, _after = 9;

  void _tick(Timer _) {
    final at = _levels.length;
    final speaks = at >= _before && at < _before + _speaking;
    _levels.add(
      speaks && at % 9 != 8
          ? .25 + .7 * (math.sin(at * 1.9) * math.sin(at * .47 + 1)).abs()
          : .05 + .04 * math.sin(at * 1.3).abs(),
    );
    notifyListeners();
    if (_levels.length >= _before + _speaking + _after) _talk.endSpeech();
  }

  @override
  void dispose() {
    _clock.cancel();
    super.dispose();
  }
}

/// The assistant's talk: what has been said, and the script that goes on with
/// it. No network and no model: every answer is written in advance, and its
/// figures, names and dates are read from the workspace. What it is allowed
/// to do really happens there.
class StintAssistant extends ChangeNotifier {
  StintAssistant(this.model);

  final StintController model;

  /// What is being typed; it outlives a visit to another place.
  final field = TextEditingController();

  final List<AssistantEntry> _entries = [];
  late final List<AssistantEntry> entries = UnmodifiableListView(_entries);

  /// Whether an answer is on its way.
  bool busy = false;

  /// Whether it was stopped, to go on later.
  bool paused = false;

  /// The message being spoken; null while none is.
  AssistantDictation? dictation;

  /// Told what a screen reader hears; the page sets it.
  void Function(String words)? announce;

  final Set<AssistantThing> _asked = {};
  bool _lost = false;
  int _id = 0;

  // The one wait the script is in.
  Timer? _clock;
  Completer<bool>? _waiting;
  int _left = 0;

  StintWords get words => model.words;

  /// What is offered under the talk: at first, and after a question it has no
  /// answer to, all four; then those not asked yet.
  List<AssistantThing> get offers => busy
      ? const []
      : _lost
      ? AssistantThing.values
      : [
          for (final thing in AssistantThing.values)
            if (!_asked.contains(thing)) thing,
        ];

  /// How [thing] is asked for.
  String askFor(AssistantThing thing, StintWords w) => w.askFor(
    thing,
    project: _projectName(w, _workshops),
    person: _first(w, _signsPerson),
  );

  /// Picks one of the four things.
  void pick(AssistantThing thing, {AssistantVoice? voice}) {
    _begin(AssistantSaid(_id++, (w) => askFor(thing, w), voice: voice));
    _asked.add(thing);
    unawaited(switch (thing) {
      AssistantThing.week => _week(),
      AssistantThing.monday => _monday(),
      AssistantThing.brief => _brief(),
      AssistantThing.reminder => _reminder(),
    });
  }

  /// Sends what was typed.
  void send(String input) {
    final text = input.trim();
    if (text.isEmpty) return;
    field.clear();
    final thing = _named(text);
    if (thing != null) return pick(thing);
    _begin(AssistantSaid(_id++, (_) => text));
    _lost = true;
    unawaited(_unknown());
  }

  /// The thing asked for in its own words, in any of the languages.
  AssistantThing? _named(String text) {
    String bare(String text) =>
        text.toLowerCase().replaceAll(RegExp(r'[\s.?!¿¡؟。？！“”"«»]'), '');
    return AssistantThing.values
        .where(
          (thing) => StintLanguage.values.any(
            (l) => bare(askFor(thing, StintWords(l))) == bare(text),
          ),
        )
        .firstOrNull;
  }

  /// Holds the answer where it is.
  void stop() {
    if (!busy || paused) return;
    paused = true;
    _clock?.cancel();
    _turn(RawWorkState.working, RawWorkState.paused);
    notifyListeners();
  }

  /// Goes on where it was stopped.
  void goOn() {
    if (!paused) return;
    paused = false;
    _run();
    _turn(RawWorkState.paused, RawWorkState.working);
    notifyListeners();
  }

  /// Ends the talk and starts again.
  void newChat() {
    _drop();
    for (final entry in _entries) {
      _free(entry);
    }
    _entries.clear();
    _asked.clear();
    _lost = false;
    notifyListeners();
  }

  /// Begins a spoken message.
  void speak() {
    if (dictation != null || (busy && !paused)) return;
    dictation = AssistantDictation._(
      this,
      offers.firstOrNull ?? AssistantThing.week,
    );
    notifyListeners();
  }

  /// Drops the spoken message.
  void cancelSpeech() {
    dictation?.dispose();
    dictation = null;
    notifyListeners();
  }

  /// Sends the spoken message.
  void endSpeech() {
    final spoken = dictation;
    if (spoken == null) return;
    dictation = null;
    final voice = AssistantVoice(List.unmodifiable(spoken._levels));
    spoken.dispose();
    pick(spoken.thing, voice: voice);
  }

  @override
  void dispose() {
    _drop();
    dictation?.dispose();
    for (final entry in _entries) {
      _free(entry);
    }
    field.dispose();
    super.dispose();
  }

  void _free(AssistantEntry entry) {
    if (entry is AssistantAnswer) entry.card?.dispose();
    entry.dispose();
  }

  // The script.

  void _begin(AssistantSaid said) {
    dictation?.dispose();
    dictation = null;
    _drop();
    busy = true;
    _lost = false;
    _entries.add(said);
    notifyListeners();
  }

  /// Leaves the answer under way as it stands.
  void _drop() {
    _clock?.cancel();
    final waiting = _waiting;
    _waiting = null;
    waiting?.complete(false);
    _turn(RawWorkState.working, RawWorkState.paused);
    busy = paused = false;
    final last = _entries.lastOrNull;
    if (last is AssistantAnswer && !last.whole) {
      last
        ..left = !last.done
        ..whole = last.done
        .._tell();
    }
  }

  /// Turns the work under way [from] one state [to] another. Only the newest
  /// work can be under way.
  void _turn(RawWorkState from, RawWorkState to) {
    final work = _entries.whereType<AssistantWork>().lastOrNull;
    if (work == null || work.state != from) return;
    work.state = to;
    for (final (i, (title, state)) in work.steps.indexed) {
      if (state == from) work.steps[i] = (title, to);
    }
    work._tell();
  }

  /// True after [ms]; false when the talk went elsewhere meanwhile.
  Future<bool> _wait(int ms) {
    final waiting = _waiting = Completer<bool>();
    _left = ms;
    if (!paused) _run();
    return waiting.future;
  }

  void _run() {
    if (_waiting == null) return;
    _clock = Timer(Duration(milliseconds: _left), () {
      final waiting = _waiting;
      _waiting = null;
      waiting?.complete(true);
    });
  }

  T _add<T extends AssistantEntry>(T entry) {
    _entries.add(entry);
    notifyListeners();
    return entry;
  }

  /// Folds [card] into [outcome], and says it.
  void _fold(AssistantCard card, AssistantOutcome outcome) {
    card._change(() => card.outcome = outcome);
    announce?.call(outcome.text(words));
  }

  /// Works through [steps], then is [title]. A step that fails fails it.
  Future<bool> _work(
    AssistantText working,
    List<(AssistantText, RawWorkState)> steps,
    AssistantText title,
  ) async {
    if (!await _wait(420)) return false;
    final work = _add(AssistantWork(_id++, working));
    if (!await _wait(500)) return false;
    for (final (i, (name, state)) in steps.indexed) {
      work
        ..steps.add((name, RawWorkState.working))
        .._tell();
      if (!await _wait(state == RawWorkState.failed ? 1300 : 460)) return false;
      work.steps[i] = (name, state);
      if (i == steps.length - 1) {
        work
          ..title = title
          ..state = state;
      }
      work._tell();
    }
    return _wait(380);
  }

  /// Writes an answer of [paragraphs], [card] under it.
  Future<void> _answer(
    List<AssistantText> paragraphs, {
    AssistantCard? card,
  }) async {
    final answer = _add(AssistantAnswer(_id++, paragraphs, card: card));
    if (!await _wait(520)) return;
    announce?.call(words.answerStarted);
    final length = paragraphs.fold(0, (n, text) => n + text(words).length);
    // Bursts, as they come over a network.
    final random = math.Random(answer.id);
    while (answer.come < length) {
      if (!await _wait(20 + random.nextInt(70))) return;
      answer
        ..come += 3 + random.nextInt(random.nextInt(5) == 0 ? 40 : 11)
        .._tell();
    }
    // The last words are read before the card moves them.
    if (!await _wait(card == null ? 60 : 280)) return;
    answer
      ..done = true
      .._tell();
    // Its rows come one after the other, then its buttons.
    final rows = card?.rows.length ?? 0;
    final steps = rows == 0 ? 0 : rows + 1;
    if (!await _wait(card == null ? 200 : 460 + 160 * steps)) return;
    answer
      ..whole = true
      .._tell();
    busy = false;
    announce?.call(
      card?.state == RawWorkState.needsYou
          ? words.answerNeeded
          : words.answerFinished,
    );
    notifyListeners();
  }

  Future<void> _unknown() async {
    if (!await _wait(420)) return;
    await _answer([(w) => w.onlyTheseFour]);
  }

  // The four things.

  static const _workshops = 'workshops',
      _signs = 'ST-107',
      _signsPerson = 'sam';

  String _projectName(StintWords w, String id) =>
      w.text(everyProject.firstWhere((p) => p.id == id).name);

  String _first(StintWords w, String person) =>
      w.firstName(w.text(team.firstWhere((p) => p.id == person).name));

  Future<void> _week() async {
    final monday = mondayOf(studyToday);
    final entries = model.entriesFor(monday);
    final daily = model.dailyMinutes(monday);
    final before = model.totalMinutes(addDays(monday, -7));
    final total = daily.fold(0, (sum, day) => sum + day);
    final worked = [
      for (var i = 0; i < 7; i++)
        if (daily[i] > 0) i,
    ];
    if (!await _work((w) => w.readingTimesheet, [
      for (final i in worked)
        ((w) => w.dayAndTime(addDays(monday, i), daily[i]), RawWorkState.done),
      ((w) => w.theWeekBefore(before), RawWorkState.done),
    ], (w) => w.lookedAtEntries(entries.length))) {
      return;
    }
    if (entries.isEmpty) return _answer([(w) => w.noWeekYet]);

    final change = total - before;
    final longest = worked.reduce((a, b) => daily[b] > daily[a] ? b : a);
    final shares = <String, int>{};
    for (final e in entries) {
      shares[e.project] = (shares[e.project] ?? 0) + e.end - e.start;
    }
    final most = shares.entries.reduce((a, b) => b.value > a.value ? b : a);
    final running = model.data.tasks
        .where((t) => t.id == model.data.timer?.taskId)
        .firstOrNull;
    String minutes(StintWords w, int value) => w.duration(value);
    final card =
        AssistantCard(
            title: (w) => w.weekRange(monday),
            bars: [
              for (var i = 0; i < 7; i++)
                (
                  label: (w) => w.weekdayShort(addDays(monday, i)),
                  short: (w) => w.weekdayNarrow(addDays(monday, i)),
                  spoken: (w) => w.dayAndTime(addDays(monday, i), daily[i]),
                  value: daily[i] / 60,
                  now: addDays(monday, i) == studyToday,
                ),
            ],
            figures: [
              (label: (w) => w.weekTotal, value: total, format: minutes),
              (
                label: (w) => w.averageDay,
                value: (total / worked.length).round(),
                format: minutes,
              ),
              (
                label: (w) => w.thanBefore(change),
                value: change.abs(),
                format: minutes,
              ),
            ],
          )
          ..buttons = [
            (
              label: (w) => w.openTheReport,
              onPressed: () => model
                ..navigate(Place.time)
                ..showTime(TimeView.report),
              main: false,
            ),
          ];
    await _answer([
      (w) => w.weekInWords(total, change),
      (w) => w.weekMostly(
        _projectName(w, most.key),
        most.value,
        addDays(monday, longest),
        daily[longest],
      ),
      if (running != null) (w) => w.timerNotCounted(w.text(running.title)),
    ], card: card);
  }

  Future<void> _monday() async {
    final monday = addDays(mondayOf(studyToday), 7);
    final mine = model.openTasks.where((t) => t.assignee == 'maya').toList();
    final free = mine
        .where((t) => t.id != model.data.timer?.taskId)
        .where((t) => !(calendarDay(t.due) == monday && t.reminder))
        .take(4)
        .toList();
    if (!await _work((w) => w.lookingAtTasks, [
      if (free.isEmpty)
        ((w) => w.lookedAtTasks(mine.length), RawWorkState.done)
      else
        for (final task in free)
          ((w) => w.taskDue(w.text(task.title), task.due), RawWorkState.done),
    ], (w) => w.lookedAtTasks(mine.length))) {
      return;
    }
    if (free.isEmpty) return _answer([(w) => w.nothingForMonday]);

    // One after the other from nine, a quarter of an hour between them, and
    // nothing from twelve to one.
    final starts = <String, int>{};
    var at = 9 * 60;
    for (final task in free) {
      if (at < 13 * 60 && at + task.estimate > 12 * 60) at = 13 * 60;
      starts[task.id] = at;
      at += task.estimate + 15;
    }
    final card = AssistantCard(
      title: (w) => w.dayHeading(monday),
      rows: [
        for (final task in free)
          (
            id: task.id,
            lead: (w) =>
                w.fromTo(starts[task.id]!, starts[task.id]! + task.estimate),
            title: (w) => w.text(task.title),
            note: (w) => _projectName(w, task.project),
          ),
      ],
    );
    void leave() => _fold(card, (
      state: null,
      text: (w) => w.mondayLeft,
      action: (w) => w.showAgain,
      onAction: card._open,
    ));
    void add() {
      final before = {
        for (final task in model.data.tasks)
          if (card.rows.any((row) => row.id == task.id)) task.id: task,
      };
      model.saveTasks([
        for (final task in before.values)
          task.copyWith(
            due: monday,
            reminder: true,
            reminderMinute: starts[task.id],
          ),
      ]);
      _fold(card, (
        state: RawWorkState.done,
        text: (w) => w.blocksAdded(before.length),
        action: (w) => w.undo,
        onAction: () {
          // Only the day and the reminder go back: what else was changed
          // since stays.
          model.saveTasks([
            for (final task in model.data.tasks)
              if (before[task.id] case final was?)
                task.copyWith(
                  due: was.due,
                  reminder: was.reminder,
                  reminderMinute: was.reminderMinute,
                ),
          ]);
          card._open();
        },
      ));
    }

    card
      ..buttons = [
        (label: (w) => w.addToMonday, onPressed: add, main: true),
        (label: (w) => w.notNow, onPressed: leave, main: false),
      ]
      ..onRemove = (row) {
        card._change(
          () => card.rows = [
            for (final other in card.rows)
              if (other.id != row.id) other,
          ],
        );
        if (card.rows.isEmpty) leave();
      };
    await _answer([(w) => w.mondayInWords(monday)], card: card);
  }

  Future<void> _brief() async {
    final plan = model.data.plans[_workshops];
    if (plan == null) {
      if (await _wait(420)) await _answer([(w) => w.noBrief]);
      return;
    }
    final before = plan.brief;
    const after = shorterWorkshopBrief;
    // The two say the same, line for line.
    List<RawCodeLine> lines(StintWords w) {
      final old = w.text(before).split('\n');
      final next = w.text(after).split('\n');
      return [
        for (var i = 0; i < old.length; i++)
          if (old[i] == next[i])
            RawCodeLine(old[i])
          else ...[
            RawCodeLine(old[i], change: RawLineChange.removed),
            RawCodeLine(next[i], change: RawLineChange.added),
          ],
      ];
    }

    int length(StintWords w, TeamText text) => w.lengthOf(w.text(text));
    final short = before == after;
    if (!await _work((w) => w.readingBrief, [
      ((w) => w.readWords(length(w, before)), RawWorkState.done),
      if (!short)
        (
          (w) => w.saidTwice(
            lines(w).where((l) => l.change == RawLineChange.added).length,
          ),
          RawWorkState.done,
        ),
    ], (w) => w.readWords(length(w, before)))) {
      return;
    }
    if (short) return _answer([(w) => w.alreadyShort(length(w, before))]);

    final card = AssistantCard(
      title: (w) => w.briefOfProject(_projectName(w, _workshops)),
      lines: lines,
    );
    card.buttons = [
      (
        label: (w) => w.keep,
        onPressed: () {
          model.setBrief(_workshops, after);
          _fold(card, (
            state: RawWorkState.done,
            text: (w) => w.briefKept(length(w, after)),
            action: (w) => w.undo,
            onAction: () {
              model.setBrief(_workshops, before);
              card._open();
            },
          ));
        },
        main: true,
      ),
      (
        label: (w) => w.undo,
        onPressed: () => _fold(card, (
          state: null,
          text: (w) => w.briefLeft,
          action: (w) => w.showAgain,
          onAction: card._open,
        )),
        main: false,
      ),
    ];
    await _answer([
      (w) => w.shorterInWords(length(w, before), length(w, after)),
    ], card: card);
  }

  Future<void> _reminder() async {
    Task? signs() => model.data.tasks
        .where((t) => t.id == _signs && t.assignee == _signsPerson && !t.done)
        .firstOrNull;
    final task = signs();
    if (task == null) {
      if (!await _wait(420)) return;
      return _answer([(w) => w.noOpenSigns(_first(w, _signsPerson))]);
    }
    if (!await _work((w) => w.writingTo(_first(w, _signsPerson)), [
      ((w) => w.taskDue(w.text(task.title), task.due), RawWorkState.done),
      ((w) => w.emailTo(_first(w, _signsPerson)), RawWorkState.failed),
    ], (w) => w.emailNotConnected)) {
      return;
    }
    final card = AssistantCard(
      title: (w) => w.howToRemind(_first(w, _signsPerson)),
      state: RawWorkState.needsYou,
    );
    void open(TaskView view) {
      final task = model.data.tasks.where((t) => t.id == _signs).firstOrNull;
      if (task == null) return;
      model
        ..openTask(task)
        ..showTask(view);
    }

    card.buttons = [
      (
        label: (w) => w.byComment,
        onPressed: () {
          unawaited(
            model.comment(
              _signs,
              words.signsComment(_first(words, _signsPerson), task.due),
            ),
          );
          _fold(card, (
            state: RawWorkState.done,
            text: (w) => w.commentStands(w.text(task.title)),
            action: (w) => w.openTheTask,
            onAction: () => open(TaskView.comments),
          ));
        },
        main: false,
      ),
      (
        label: (w) => w.byReminder,
        onPressed: () {
          if (signs() case final task?) {
            model.saveTasks([task.copyWith(reminder: true)]);
          }
          _fold(card, (
            state: RawWorkState.done,
            text: (w) => w.reminderStands(
              _first(w, _signsPerson),
              task.due,
              task.reminderMinute,
            ),
            action: (w) => w.openTheTask,
            onAction: () => open(TaskView.details),
          ));
        },
        main: false,
      ),
      (
        label: (w) => w.notNow,
        onPressed: () => _fold(card, (
          state: null,
          text: (w) => w.notReminded,
          action: (w) => w.showAgain,
          onAction: card._open,
        )),
        main: false,
      ),
    ];
    await _answer([
      (w) => w.nothingSent(w.text(task.title), task.due),
    ], card: card);
  }
}
